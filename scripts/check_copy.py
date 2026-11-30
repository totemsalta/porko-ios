#!/usr/bin/env python3
"""Comprueba que la copy del spec siga escrita en el fuente."""

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEXT = "\n".join(path.read_text(encoding="utf-8") for path in (ROOT / "Porko").rglob("*.swift"))

REQUIRED = [
    "Sumate a Porko 🐷",
    "Juntá plata con tus amigos sin perseguir a nadie.",
    "Tu nombre",
    "Tu mail",
    "Creá una contraseña",
    "Crear mi cuenta",
    "¿Ya tenés cuenta? Entrá",
    "Te mandamos un mail. Tocá el link y listo.",
    "Los más rápidos del Porko",
    "todavía pensando…",
    "Ey, el chanchito tiene hambre 🐷 Te falta poner ",
    "Sos el último que falta. No lo dejes con la panza vacía 👇",
    "Hoy cierra el Porko. ¿Ponés o te ponemos? 😅",
    "Recordarle por WhatsApp",
    "¡Hola! Te falta tu parte del Porko 🐷 Pagala acá: porko.app/p/",
    "ya puso en el Porko. Faltan ",
    "pagó en ",
    "¡Un rayo! ⚡",
    "Tus Porkos",
    "Pagar mi parte",
    "whatsapp",
]

missing = [item for item in REQUIRED if item not in TEXT]
if missing:
    raise SystemExit("Falta copy:\n" + "\n".join(missing))
print(f"copy ok ({len(REQUIRED)})")
