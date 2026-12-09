#!/usr/bin/env python3
"""Comprueba contra una API en marcha que ningún club ve ni toca lo de otro.

Úsalo solo con una base de datos de PRUEBAS: crea clubes que se quedan en
ella. El registro admite 5 intentos por hora: reinicia la API para repetirlo. Antes crea un administrador con `dotnet run -- create-admin`.

    API_URL=http://localhost:5080 ADMIN_EMAIL=... python3 check_privacy.py
"""
import datetime
import getpass
import json
import os
import secrets
import urllib.error
import urllib.request
import uuid

URL = os.environ.get("API_URL", "http://localhost:5080")
FAILED = []


def call(method, path, token=None, body=None):
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = "Bearer " + token
    data = None if body is None else json.dumps(body).encode()
    request = urllib.request.Request(URL + path, data, headers, method=method)
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            text = response.read()
            return response.status, json.loads(text) if text else None
    except urllib.error.HTTPError as error:
        return error.code, None


def check(name, ok):
    print(("OK    " if ok else "FALLO ") + name)
    if not ok:
        FAILED.append(name)


def login(email, password):
    status, body = call("POST", "/auth/login", body={"email": email, "password": password})
    if status != 200:
        raise SystemExit(f"No se pudo iniciar sesión con {email} ({status}).")
    return body["access_token"]


def match(team):
    now = datetime.datetime.now(datetime.timezone.utc).isoformat()
    return {
        "team_id": team, "opponent": "Rival", "date": now, "is_home": True,
        "status": "scheduled", "updated_at": now,
        "lineup": [{"number": 9, "name": "Jugador", "role": "starter"}],
    }


def registration(admin, run, password, other_club, other_team, other_user, other_coach):
    """Un club se registra, se aprueba y su administrador solo gestiona lo suyo."""
    name = f"Prueba R {run}"
    email = f"jefe-r-{run}@prueba.test"
    form = {"club_name": name, "full_name": "Jefe", "email": email,
            "password": password, "accept_privacy": True}

    def sign_in(secret=password):
        return call("POST", "/auth/login", body={"email": email, "password": secret})[0]

    check("sin aceptar la privacidad no se registra",
          call("POST", "/auth/register-club", body={**form, "accept_privacy": False})[0] == 400)
    check("un club se registra", call("POST", "/auth/register-club", body=form)[0] == 202)
    check("no se puede registrar dos veces", call("POST", "/auth/register-club", body=form)[0] == 409)
    check("pendiente: no entra", sign_in() == 403)
    check("pendiente con mala contraseña: no se delata", sign_in("otra-distinta") == 401)

    listed = next(c for c in call("GET", "/api/admin/clubs", admin)[1] if c["name"] == name)
    check("el admin ve la solicitud y quién la envía",
          listed["status"] == "pending" and listed["contact_email"] == email)
    check("aprueba", call("POST", f"/api/admin/clubs/{listed['id']}/approve", admin)[0] == 204)
    check("un club activo no se puede rechazar",
          call("DELETE", f"/api/admin/clubs/{listed['id']}", admin)[0] == 404)
    boss = login(email, password)

    check("el club no ve la lista de clubes", call("GET", "/api/admin/clubs", boss)[0] == 403)
    check("ni aprueba", call("POST", f"/api/admin/clubs/{listed['id']}/approve", boss)[0] == 403)

    def new_user(alias, role):
        return call("POST", "/api/admin/users", boss, {
            "club_id": other_club, "email": f"{alias}-{run}@prueba.test",
            "password": password, "role": role})[0]

    check("crea un entrenador", new_user("entrenador-r", "trainer") == 204)
    mine = call("GET", f"/api/admin/users?club_id={other_club}", boss)[1]
    check("aunque pida otro club, queda y lista en el suyo",
          sorted(u["role"] for u in mine) == ["club_admin", "trainer"])
    check("no crea administradores", new_user("x-r", "admin") == 400)
    check("ni otro administrador de club", new_user("y-r", "club_admin") == 400)

    changes = {"role": "coordinator", "full_name": "X", "password": "contraseña-nueva"}
    check("no cambia usuarios de otro club",
          call("PUT", f"/api/admin/users/{other_user}", boss, changes)[0] == 404)
    check("ni los borra", call("DELETE", f"/api/admin/users/{other_user}", boss)[0] == 404)
    check("ni les asigna equipos",
          call("PUT", f"/api/admin/users/{other_user}/teams", boss, {"team_ids": []})[0] == 404)
    trainer = next(u["id"] for u in mine if u["role"] == "trainer")
    check("no asigna equipos ajenos",
          call("PUT", f"/api/admin/users/{trainer}/teams", boss, {"team_ids": [other_team]})[0] == 409)
    own = next(u["id"] for u in mine if u["role"] == "club_admin")
    check("no se borra a sí mismo", call("DELETE", f"/api/admin/users/{own}", boss)[0] == 404)
    check("no ve equipos de otros clubes",
          not any(t["id"] == other_team for t in call("GET", "/api/teams", boss)[1]))
    squad, squad_name = str(uuid.uuid4()), {"name": "Alevín", "category": "Alevín"}
    check("crea un equipo de su club",
          call("PUT", f"/api/teams/{squad}", boss, squad_name)[0] == 204)
    check("y lo cambia", call("PUT", f"/api/teams/{squad}", boss, squad_name)[0] == 204)
    check("lo asigna a su entrenador",
          call("PUT", f"/api/admin/users/{trainer}/teams", boss, {"team_ids": [squad]})[0] == 204)
    player = [{"first_name": "Marcos", "last_name": "García", "number": 7}]
    check("da de alta jugadores",
          call("POST", f"/api/teams/{squad}/players", boss, player)[0] == 204)
    roster = call("GET", f"/api/teams/{squad}/players", boss)[1]
    check("y los ve", [p["first_name"] for p in roster] == ["Marcos"])
    check("no da de alta en equipos de otro club",
          call("POST", f"/api/teams/{other_team}/players", boss, player)[0] == 403)
    check("el otro club no ve la plantilla",
          call("GET", f"/api/teams/{squad}/players", other_coach)[1] == [])
    check("ni la cambia",
          call("PUT", f"/api/players/{roster[0]['id']}", other_coach, player[0])[0] == 403)
    check("ni la borra",
          call("DELETE", f"/api/players/{roster[0]['id']}", other_coach)[0] == 403)
    check("da de baja", call("DELETE", f"/api/players/{roster[0]['id']}", boss)[0] == 204)
    check("solo se descargan webs de la federación", call(
        "POST", "/api/federation-page", boss, {"url": "https://example.com/"})[0] == 400)
    check("no cambia equipos de otro club",
          call("PUT", f"/api/teams/{other_team}", boss, squad_name)[0] == 403)

    for user_id in (trainer, own):
        call("DELETE", f"/api/admin/users/{user_id}", admin)

    rejected = {**form, "club_name": f"Prueba X {run}", "email": f"x-{run}@prueba.test"}
    call("POST", "/auth/register-club", body=rejected)
    pending = next(c["id"] for c in call("GET", "/api/admin/clubs", admin)[1]
                   if c["name"] == rejected["club_name"])
    check("el admin rechaza", call("DELETE", f"/api/admin/clubs/{pending}", admin)[0] == 204)
    check("la cuenta rechazada desaparece", call(
        "POST", "/auth/login", body={"email": rejected["email"], "password": password})[0] == 401)


def main():
    admin = login(os.environ["ADMIN_EMAIL"],
                  os.environ.get("ADMIN_PASSWORD") or getpass.getpass("Contraseña del admin: "))
    run = secrets.token_hex(4)
    password = secrets.token_urlsafe(16)
    users = []

    def club(name):
        call("POST", "/api/admin/clubs", admin, {"name": name})
        return next(c["id"] for c in call("GET", "/api/admin/clubs", admin)[1] if c["name"] == name)

    def user(club_id, alias, role):
        email = f"{alias}-{run}@prueba.test"
        status, _ = call("POST", "/api/admin/users", admin, {
            "club_id": club_id, "email": email, "password": password, "role": role})
        check(f"el admin crea a {alias}", status == 204)
        listed = call("GET", f"/api/admin/users?club_id={club_id}", admin)[1]
        users.append(next(u["id"] for u in listed if u["email"] == email))
        return users[-1], login(email, password)

    a, b = club(f"Prueba A {run}"), club(f"Prueba B {run}")
    try:
        _, coach_a = user(a, "entrenador-a", "trainer")
        second_id, second_a = user(a, "segundo-a", "trainer")
        _, boss_a = user(a, "coordinador-a", "coordinator")
        _, coach_b = user(b, "entrenador-b", "trainer")
        _, boss_b = user(b, "coordinador-b", "coordinator")

        team, game = str(uuid.uuid4()), str(uuid.uuid4())
        name = {"name": "Infantil", "category": ""}
        check("el entrenador crea su equipo", call("PUT", f"/api/teams/{team}", coach_a, name)[0] == 204)
        check("y su partido", call("PUT", f"/api/matches/{game}", coach_a, match(team))[0] == 204)

        def sees(token, query=""):
            teams = call("GET", "/api/teams" + query, token)[1]
            matches = call("GET", "/api/matches" + query, token)[1]
            lineup = call("GET", f"/api/matches/{game}/lineup", token)[1]
            return (any(t["id"] == team for t in teams), any(m["id"] == game for m in matches),
                    len(lineup) > 0)

        all_, none = (True, True, True), (False, False, False)
        check("el entrenador ve lo suyo", sees(coach_a) == all_)
        check("el coordinador ve su club", sees(boss_a) == all_)
        check("el admin lo ve", sees(admin, f"?club_id={a}") == all_)
        check("otro entrenador del club sin asignar no ve nada", sees(second_a) == none)
        check("el otro club (entrenador) no ve nada", sees(coach_b) == none)
        check("el otro club (coordinador) no ve nada", sees(boss_b) == none)
        check("ni pidiendo el club ajeno", sees(boss_b, f"?club_id={a}") == none)

        for who, token in [("otro club", coach_b), ("compañero sin asignar", second_a)]:
            check(f"{who}: no puede cambiar el equipo",
                  call("PUT", f"/api/teams/{team}", token, name)[0] == 403)
            check(f"{who}: no puede cambiar el partido",
                  call("PUT", f"/api/matches/{game}", token, match(team))[0] == 403)
        other = str(uuid.uuid4())
        call("PUT", f"/api/teams/{other}", coach_b, name)
        check("no se puede llevar un partido ajeno a un equipo propio",
              call("PUT", f"/api/matches/{game}", coach_b, match(other))[0] == 403)
        check("el admin no puede asignar un equipo de otro club",
              call("PUT", f"/api/admin/users/{second_id}/teams", admin, {"team_ids": [other]})[0] == 409)
        check("el coordinador no puede escribir",
              call("PUT", f"/api/teams/{team}", boss_a, name)[0] == 403)
        for who, token in [("coordinador", boss_a), ("entrenador", coach_a)]:
            check(f"{who}: sin acceso a la administración",
                  call("GET", "/api/admin/clubs", token)[0] == 403)

        registration(admin, run, password, a, team, second_id, coach_b)

        call("PUT", f"/api/admin/users/{second_id}/teams", admin, {"team_ids": [team]})
        check("al asignarle el equipo, lo ve", sees(second_a) == all_)
        call("DELETE", f"/api/admin/users/{second_id}", admin)
        check("al darlo de baja, pierde el acceso al momento",
              call("GET", "/api/teams", second_a)[0] == 401)
    finally:
        for user_id in users:
            call("DELETE", f"/api/admin/users/{user_id}", admin)

    print(f"\n{len(FAILED)} fallos")
    raise SystemExit(1 if FAILED else 0)


if __name__ == "__main__":
    main()
