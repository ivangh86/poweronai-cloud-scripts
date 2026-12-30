"""Portal de partes: una web pequeña para publicar en Azure App Service."""
from flask import Flask, abort, redirect, render_template, request

app = Flask(__name__)
app.config["MAX_CONTENT_LENGTH"] = 8 * 1024

PROVINCIAS = ["Madrid", "Sevilla", "Valencia", "Zaragoza"]
TIPOS = ["Auto", "Comercio", "Hogar"]

# Los partes viven en la memoria: al reiniciar la web vuelven a ser estos diez.
# Vale con un solo proceso, que es como arranca App Service. Con más, usa una base de datos.
PARTES = [
    {"numero": numero, "cliente": cliente, "provincia": provincia, "tipo": tipo, "estado": estado}
    for numero, cliente, provincia, tipo, estado in [
        ("P-1001", "Panadería El Molino", "Sevilla", "Comercio", "Abierto"),
        ("P-1002", "Talleres Ribera", "Zaragoza", "Auto", "Cerrado"),
        ("P-1003", "Comunidad Los Olmos", "Madrid", "Hogar", "Abierto"),
        ("P-1004", "Librería Atenea", "Madrid", "Comercio", "Abierto"),
        ("P-1005", "Autoescuela Norte", "Valencia", "Auto", "Abierto"),
        ("P-1006", "Floristería Azahar", "Valencia", "Comercio", "Cerrado"),
        ("P-1007", "Comunidad Las Acacias", "Sevilla", "Hogar", "Abierto"),
        ("P-1008", "Transportes Duero", "Madrid", "Auto", "Abierto"),
        ("P-1009", "Cafetería La Plaza", "Zaragoza", "Comercio", "Abierto"),
        ("P-1010", "Comunidad El Pinar", "Madrid", "Hogar", "Cerrado"),
    ]
]
MAXIMO = 50


@app.get("/")
def inicio():
    return render_template(
        "index.html",
        partes=PARTES[::-1],
        abiertos=sum(p["estado"] == "Abierto" for p in PARTES),
        provincias=PROVINCIAS,
        tipos=TIPOS,
    )


@app.post("/partes")
def crear():
    cliente = request.form.get("cliente", "").strip()
    provincia = request.form.get("provincia")
    tipo = request.form.get("tipo")
    if not 0 < len(cliente) <= 60 or provincia not in PROVINCIAS or tipo not in TIPOS:
        abort(400, "Revisa los datos del parte.")
    if len(PARTES) >= MAXIMO:
        abort(409, "Esta web de ejemplo admite 50 partes. Reiníciala para empezar de nuevo.")
    PARTES.append({
        "numero": f"P-{1001 + len(PARTES)}",
        "cliente": cliente,
        "provincia": provincia,
        "tipo": tipo,
        "estado": "Abierto",
    })
    return redirect("/", code=303)
