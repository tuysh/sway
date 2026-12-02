// 重音テト × Gruvbox — pantalla de inicio de sesión (tema de SDDM)
//
// «La partitura en blanco»: el fondo es un pentagrama que se abre en el centro, y ahí va el
// retrato de quien entra, como la primera nota. Arriba, la hora en grande; alrededor del
// retrato, un anillo que da una vuelta por minuto y un ecualizador que late y salta al
// teclear; debajo, el nombre y la contraseña, que se escribe como notas sobre un pentagrama.
// Con varias cuentas, las vecinas asoman a los lados (clic o flechas ← →).
//
// Solo usa QtQuick básico (formas, Canvas y animaciones): sirve igual con Qt 5.15 y Qt 6 y
// no depende de módulos que el greeter pueda no tener.
// Probar sin cerrar sesión:  sddm-greeter-qt6 --test-mode --theme sddm/teto   ·   qml6 sddm/probar.qml
import QtQuick 2.15

Rectangle {
    id: raiz
    width: 1920
    height: 1080
    color: bg

    // Paleta (la misma de waybar, rofi y GTK)
    readonly property color bg: "#1d2021"
    readonly property color bg2: "#32302f"
    readonly property color fg: "#ebdbb2"
    readonly property color brillante: "#fbf1c7"
    readonly property color atenuado: "#a89984"
    readonly property color carmesi: "#e84a6f"
    readonly property color rosa: "#f4708e"
    readonly property color rubor: "#f2a6c8"
    readonly property color vino: "#a92f50"
    readonly property color amarillo: "#fabd2f"
    readonly property color cristal: Qt.rgba(0.114, 0.125, 0.129, 0.80)
    readonly property color bordeVino: Qt.rgba(0.663, 0.184, 0.314, 0.60)

    // Todo se dibuja para 1920×1080 y se escala con la pantalla
    readonly property real u: Math.max(0.5, Math.min(height / 1080, width / 1500))
    // Los textos pequeños no encogen tanto: en 1366×768 quedarían de 9 px
    readonly property real ut: Math.max(u, 0.85)

    // Centro del retrato: el hueco del pentagrama del fondo (LOGIN_CENTRO en fondos/generar.py).
    // El fondo se recorta para llenar la pantalla, así que el punto se calcula sobre la imagen
    readonly property real cx: width / 2
    readonly property real cy: fondo.status === Image.Ready && fondo.implicitHeight > 0
        ? (height - fondo.implicitHeight * escalaFondo) / 2 + 0.47 * fondo.implicitHeight * escalaFondo
        : height * 0.47
    readonly property real escalaFondo: fondo.implicitWidth > 0
        ? Math.max(width / fondo.implicitWidth, height / fondo.implicitHeight) : 1

    // Medidas del retrato y de lo que lo rodea
    readonly property real diametro: 184 * u
    readonly property real radioAnillo: diametro / 2 + 13 * u
    readonly property real radioBarras: diametro / 2 + 27 * u
    readonly property int barras: 72

    // La última sesión usada; si SDDM no recuerda ninguna da -1, y entonces va la primera
    property int sesion: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string aviso: ""
    property bool fallo: false
    property bool dentro: false
    // Se mandó la contraseña y SDDM aún no ha contestado
    property bool pendiente: false

    // Usuarios: SDDM los detecta (cuentas normales del equipo) y los da en userModel.
    // «elegido» es la posición en esa lista; «manual» es «otra cuenta», para escribir el nombre
    property int elegido: -1
    property bool manual: false
    readonly property int cuentas: fichas.count
    readonly property var actual: ficha(manual ? cuentas : elegido)

    // Ecualizador: «energia» sube con cada tecla y se apaga sola
    property real energia: 0
    property real compas: 0
    property var niveles: []
    // Entrada en escena: de 0 a 1,6; cada bloque aparece con su retraso
    property real escena: 0

    // Las fuentes van dentro del tema (las copia scripts/login.sh): el usuario «sddm» no ve
    // las de ~/.local/share/fonts
    FontLoader { id: negrita; source: "fuentes/JetBrainsMonoNerdFont-Bold.ttf" }
    FontLoader { source: "fuentes/JetBrainsMonoNerdFont-ExtraBold.ttf" }
    FontLoader { source: "fuentes/JetBrainsMonoNerdFont-Medium.ttf" }
    readonly property string fuente: negrita.status === FontLoader.Ready ? negrita.name : "JetBrainsMono Nerd Font"

    function mezcla(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1)
    }
    // Cuánto ha aparecido ya un bloque (0–1) según su turno de entrada
    function aparece(turno) { return Math.max(0, Math.min(1, (escena - turno * 0.16) / 0.7)) }

    // Datos de la cuenta en la posición i (la que sigue a la última es «otra cuenta»)
    function ficha(i) {
        var f = (i >= 0 && i < fichas.count) ? fichas.itemAt(i) : null
        if (f)
            return { nombre: f.nombre, titulo: f.titulo, foto: f.foto, letra: f.titulo.charAt(0).toUpperCase(), otra: false }
        return { nombre: "", titulo: "Otra cuenta", foto: "", letra: "󰀄", otra: true }
    }
    function vecina(paso) {
        var n = cuentas + 1
        var pos = manual ? cuentas : elegido
        return ficha((pos + paso + n) % n)
    }
    function saludo() {
        var h = new Date().getHours()
        return h >= 5 && h < 12 ? "buenos días" : h >= 12 && h < 20 ? "buenas tardes" : "buenas noches"
    }

    function entrar() {
        // ni dos veces seguidas mientras SDDM comprueba, ni sin nombre de cuenta
        if (raiz.dentro || raiz.pendiente) return
        var nombre = raiz.manual ? usuario.text.trim() : raiz.actual.nombre
        if (nombre === "") {
            usuario.forceActiveFocus()
            return
        }
        raiz.fallo = false
        raiz.aviso = "Comprobando…"
        raiz.pendiente = true
        espera.restart()
        sddm.login(nombre, clave.text, raiz.sesion)
    }
    // Por si SDDM no llegara a contestar: que la pantalla no se quede en «Comprobando…»
    Timer {
        id: espera
        interval: 20000
        onTriggered: if (raiz.pendiente) { raiz.pendiente = false; raiz.aviso = "" }
    }

    // Pasa a la cuenta anterior o siguiente; después de la última va «otra cuenta»
    function cambiarUsuario(paso) {
        if (cuentas === 0) return       // solo existe «otra cuenta»: no hay a dónde ir
        var n = cuentas + 1
        var pos = ((manual ? cuentas : elegido) + paso + n) % n
        elegir(pos)
    }
    function elegir(pos) {
        // si había una comprobación en marcha, su respuesta ya no es para esta cuenta
        raiz.pendiente = false
        raiz.fallo = false
        raiz.aviso = ""
        clave.text = ""
        if (pos >= cuentas) {
            raiz.elegido = -1
            raiz.manual = true
            usuario.forceActiveFocus()
        } else {
            raiz.manual = false
            raiz.elegido = pos
            clave.forceActiveFocus()
        }
        cambio.restart()
    }

    Connections {
        target: sddm
        function onLoginSucceeded() {
            raiz.pendiente = false
            raiz.dentro = true
            raiz.fallo = false
            raiz.aviso = "que empiece la canción"
            raiz.energia = 1.6
        }
        function onLoginFailed() {
            // la respuesta de una cuenta que ya no está elegida no se le achaca a la nueva
            if (!raiz.pendiente) return
            raiz.pendiente = false
            clave.text = ""
            raiz.fallo = true
            raiz.aviso = "Contraseña incorrecta"
            temblor.restart()
            clave.forceActiveFocus()
        }
        function onInformationMessage(message) { raiz.fallo = true; raiz.aviso = message }
    }

    // Una ficha invisible por cuenta: userModel no deja leer sus filas desde fuera, y así
    // cada una queda a mano con fichas.itemAt(i)
    Repeater {
        id: fichas
        model: userModel
        delegate: Item {
            visible: false
            readonly property string nombre: model.name
            readonly property string titulo: (model.realName && model.realName !== "") ? model.realName : model.name
            readonly property string foto: model.icon ? model.icon.toString() : ""
        }
    }

    // ── Fondo: la partitura en blanco (fondos/teto-login.png) ──
    Image {
        id: fondo
        anchors.fill: parent
        source: Qt.resolvedUrl(config.background)
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
    }

    // Degradado de la insignia テト (carmesí → rosa → rubor)
    component Degradado: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0.0; color: raiz.carmesi }
        GradientStop { position: 0.6; color: raiz.rosa }
        GradientStop { position: 1.0; color: raiz.rubor }
    }

    // Isla de cristal oscuro con borde vino, como los módulos de la barra
    component Isla: Rectangle {
        height: 38 * u
        radius: height / 2
        color: raiz.cristal
        border { width: 1; color: raiz.bordeVino }
    }

    // ── Retrato redondo: la foto de la cuenta o, si no hay, la inicial sobre el degradado ──
    component Retrato: Item {
        id: retrato
        property string foto: ""
        property string letra: ""
        property real lado: 100
        width: lado
        height: lado
        // SDDM da un retrato genérico a quien no tiene foto: mejor la inicial
        readonly property string origen: (foto !== "" && foto.indexOf("/faces/.face.icon") === -1)
            ? Qt.resolvedUrl(foto).toString() : ""
        readonly property bool conFoto: origen !== "" && medidor.status === Image.Ready
        // La foto se carga ya reducida (una de cámara mide miles de píxeles) y derecha
        // (autoTransform obedece la marca de orientación que ponen los teléfonos)
        readonly property size carga: Qt.size(Math.round(lado * 2), Math.round(lado * 2))
        readonly property int filas: Math.max(2, Math.round(lado))
        // alto de cada tira: 1 px, o 2 en pantallas grandes (el aro, más ancho, tapa el escalón)
        readonly property int paso: lado > 200 ? 2 : 1

        // Solo sirve para saber si la foto carga. Se decodifica en otro hilo (una foto de
        // teléfono de 12 MP tarda décimas de segundo, y en el de la interfaz sería pantalla en
        // negro al arrancar y un tirón al cambiar de cuenta); las tiras la toman ya de la caché
        Image {
            id: medidor
            source: retrato.origen
            sourceSize: retrato.carga
            autoTransform: true
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: false
        }

        // La inicial, para quien no tiene foto (mientras la foto carga no se enseña: sería
        // un destello de otro color justo antes del retrato)
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            visible: !retrato.conFoto && medidor.status !== Image.Loading
            gradient: Degradado {}
            Text {
                anchors.centerIn: parent
                text: retrato.letra
                color: raiz.bg
                font { family: raiz.fuente; pixelSize: retrato.lado * 0.42; weight: Font.ExtraBold }
            }
        }
        // QtQuick básico solo recorta en rectángulo (y el lienzo, Canvas, no endereza las fotos
        // de teléfono): el círculo se arma con tiras de un píxel de alto, cada una recortada al
        // ancho del círculo a su altura. El aro de encima tapa el escalón del borde
        Item {
            anchors.fill: parent
            visible: retrato.conFoto
            // las tiras se crean una vez; al cambiar de cuenta solo cambia su imagen
            Repeater {
                model: Math.ceil(retrato.filas / retrato.paso)
                Item {
                    readonly property real radio: retrato.filas / 2 - 1
                    readonly property int arriba: index * retrato.paso
                    // distancia al centro del borde más lejano de la tira (mide un píxel de más: se
                    // pisa con la siguiente para que no se abran rendijas mientras el retrato cambia
                    // de tamaño)
                    readonly property real lejos: Math.max(Math.abs(arriba - retrato.filas / 2),
                                                           Math.abs(arriba + retrato.paso + 1 - retrato.filas / 2))
                    readonly property real media: Math.sqrt(Math.max(0, radio * radio - lejos * lejos))
                    x: Math.round(retrato.filas / 2 - media)
                    y: arriba
                    width: Math.round(2 * media)
                    height: retrato.paso + 1
                    clip: true
                    visible: width > 0
                    Image {
                        x: -parent.x
                        y: -parent.y
                        width: retrato.filas
                        height: retrato.filas
                        source: retrato.conFoto ? retrato.origen : ""
                        sourceSize: retrato.carga
                        autoTransform: true
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }
            }
        }
        // En el mismo origen que las tiras (no centrado: `lado` puede tener decimales y el
        // centrado lo dejaría medio píxel corrido, con rendijas entre la foto y el aro)
        Rectangle {
            x: 0
            y: 0
            width: retrato.filas
            height: width
            radius: width / 2
            color: "transparent"
            antialiasing: true
            border { width: Math.max(2.5, retrato.lado * 0.022); color: raiz.bg }
        }
    }

    // ── Reloj: la hora en grande, con el degradado de la insignia y un resplandor ──
    Item {
        id: reloj
        x: raiz.cx - width / 2
        y: raiz.cy - 428 * u - (1 - raiz.aparece(0)) * 24 * u
        width: 720 * u
        height: 236 * u
        opacity: raiz.aparece(0)

        property string horas: "--"
        property string minutos: "--"
        property bool pulso: true

        // Lo que pintan los dos lienzos: «cifras» (horas y minutos) solo se repinta cuando
        // cambia el minuto, y «puntos» una vez; el latido de los dos puntos es su opacidad.
        // El resplandor NO es shadowBlur: desenfocar un texto de este tamaño le cuesta al
        // lienzo cerca de un segundo y deja la pantalla sin responder. Son varios contornos
        // anchos y casi transparentes, que se pintan en milisegundos
        function pintar(ctx, lienzo, textos) {
            ctx.reset()
            var px = Math.round(150 * u)
            // «bold» y no un número: Qt 5 mide el peso de 0 a 99 y Qt 6 de 1 a 1000
            ctx.font = "bold " + px + "px \"" + raiz.fuente + "\""
            ctx.textBaseline = "alphabetic"
            ctx.textAlign = "left"
            var ancho = ctx.measureText("0").width
            var x0 = (lienzo.width - ancho * 5) / 2
            var base = lienzo.height * 0.5 + px * 0.36
            ctx.lineJoin = "round"
            var i, k
            for (k = 0; k < 9; k++) {
                ctx.lineWidth = (44 - k * 5) * u
                ctx.strokeStyle = Qt.rgba(0.91, 0.29, 0.44, 0.022 + k * 0.004)
                for (i = 0; i < textos.length; i++)
                    ctx.strokeText(textos[i][0], x0 + ancho * textos[i][1], base + px * textos[i][2])
            }
            var g = ctx.createLinearGradient(x0, 0, x0 + ancho * 5, 0)
            g.addColorStop(0, raiz.carmesi)
            g.addColorStop(0.6, raiz.rosa)
            g.addColorStop(1, raiz.rubor)
            ctx.fillStyle = g
            for (i = 0; i < textos.length; i++)
                ctx.fillText(textos[i][0], x0 + ancho * textos[i][1], base + px * textos[i][2])
        }

        Canvas {
            id: cifras
            anchors { top: parent.top; horizontalCenter: parent.horizontalCenter }
            width: parent.width
            height: 190 * u
            onPaint: reloj.pintar(getContext("2d"), cifras, [[reloj.horas, 0, 0], [reloj.minutos, 3, 0]])
        }
        Canvas {
            id: puntos
            anchors.fill: cifras
            opacity: reloj.pulso ? 1 : 0.35
            onPaint: reloj.pintar(getContext("2d"), puntos, [[":", 2, -0.04]])
        }
        Text {
            id: fecha
            // el espaciado entre letras también va tras la última: se compensa para centrar
            anchors { top: cifras.bottom; topMargin: -8 * u; horizontalCenter: parent.horizontalCenter; horizontalCenterOffset: 2.5 * u }
            color: raiz.fg
            opacity: 0.92
            font { family: raiz.fuente; pixelSize: 17 * u; weight: Font.Medium; letterSpacing: 5 * u; capitalization: Font.AllUppercase }
        }
        Timer {
            interval: 1000; running: true; repeat: true; triggeredOnStart: true
            onTriggered: {
                var ahora = new Date()
                var hh = Qt.formatTime(ahora, "HH"), mm = Qt.formatTime(ahora, "mm")
                reloj.pulso = ahora.getSeconds() % 2 === 0
                if (hh !== reloj.horas || mm !== reloj.minutos) {
                    reloj.horas = hh
                    reloj.minutos = mm
                    fecha.text = ahora.toLocaleDateString(Qt.locale("es_MX"), "dddd  ·  d 'de' MMMM")
                    cifras.requestPaint()
                }
            }
        }
        Connections {
            target: raiz
            function onFuenteChanged() { cifras.requestPaint(); puntos.requestPaint() }
            function onUChanged() { cifras.requestPaint(); puntos.requestPaint() }
        }
    }

    // ── El retrato y lo que gira a su alrededor ──
    Item {
        id: escenario
        x: Math.round(raiz.cx)
        y: Math.round(raiz.cy)
        width: 0
        height: 0
        opacity: raiz.aparece(1)
        scale: 0.86 + 0.14 * raiz.aparece(1)

        // Ecualizador en círculo: late despacio y salta con cada tecla
        Repeater {
            model: raiz.barras
            Item {
                rotation: index * 360 / raiz.barras
                Rectangle {
                    readonly property real nivel: raiz.niveles.length > index ? raiz.niveles[index] : 0.05
                    width: 3.4 * u
                    height: 5 * u + Math.min(1, nivel) * 40 * u
                    radius: width / 2
                    x: -width / 2
                    y: -(raiz.radioBarras + height)
                    // carmesí arriba, rubor abajo
                    color: raiz.mezcla(raiz.carmesi, raiz.rubor, 0.5 - 0.5 * Math.cos(index / raiz.barras * 2 * Math.PI))
                    opacity: 0.30 + 0.70 * Math.min(1, nivel * 1.6)
                }
            }
        }

        // Anillo del compás: una vuelta por minuto
        Canvas {
            id: anillo
            width: Math.round(2 * (raiz.radioAnillo + 14 * u))
            height: width
            x: -width / 2
            y: -height / 2
            property real vuelta: 0
            onVueltaChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                var c = width / 2, r = raiz.radioAnillo
                ctx.lineWidth = 2.5 * u
                ctx.strokeStyle = Qt.rgba(0.98, 0.94, 0.78, 0.13)
                ctx.beginPath()
                ctx.arc(c, c, r, 0, 2 * Math.PI)
                ctx.stroke()
                var ini = -Math.PI / 2, fin = ini + vuelta * 2 * Math.PI
                var g = ctx.createLinearGradient(c - r, c - r, c + r, c + r)
                g.addColorStop(0, raiz.carmesi)
                g.addColorStop(1, raiz.rubor)
                ctx.lineCap = "round"
                ctx.lineWidth = 4 * u
                ctx.strokeStyle = g
                ctx.beginPath()
                ctx.arc(c, c, r, ini, fin, false)
                ctx.stroke()
                // la cabeza del anillo, con un halo (sin shadowBlur: es lento)
                var px = c + r * Math.cos(fin), py = c + r * Math.sin(fin)
                ctx.fillStyle = Qt.rgba(0.91, 0.29, 0.44, 0.22)
                ctx.beginPath()
                ctx.arc(px, py, 11 * u, 0, 2 * Math.PI)
                ctx.fill()
                ctx.fillStyle = Qt.rgba(0.91, 0.29, 0.44, 0.30)
                ctx.beginPath()
                ctx.arc(px, py, 8 * u, 0, 2 * Math.PI)
                ctx.fill()
                ctx.fillStyle = raiz.brillante
                ctx.beginPath()
                ctx.arc(px, py, 5 * u, 0, 2 * Math.PI)
                ctx.fill()
            }
        }

        // Cuentas vecinas, asomadas a los lados (solo si hay más de una)
        Repeater {
            model: raiz.cuentas > 1 ? [-1, 1] : []
            Item {
                id: asomada
                readonly property var datos: raiz.vecina(modelData)
                x: Math.round(modelData * 322 * u)
                scale: zonaVecina.containsMouse ? 1.06 : 1
                Behavior on scale { NumberAnimation { duration: 160 } }
                Retrato {
                    id: retratoVecina
                    x: -Math.round(lado / 2)
                    y: -Math.round(lado / 2)
                    lado: 84 * u
                    foto: asomada.datos.foto
                    letra: asomada.datos.letra
                }
                Rectangle {
                    anchors.centerIn: retratoVecina
                    width: retratoVecina.lado + 10 * u
                    height: width
                    radius: width / 2
                    color: "transparent"
                    border { width: 1.5 * u; color: Qt.rgba(0.95, 0.65, 0.78, zonaVecina.containsMouse ? 0.65 : 0.32) }
                }
                // Atenuada, pero opaca: caen sobre el pentagrama del fondo, y si todo el
                // elemento fuera translúcido las líneas se verían a través del retrato
                Rectangle {
                    anchors.centerIn: retratoVecina
                    width: retratoVecina.lado
                    height: width
                    radius: width / 2
                    color: raiz.bg
                    opacity: zonaVecina.containsMouse ? 0 : 0.45
                    Behavior on opacity { NumberAnimation { duration: 160 } }
                }
                Text {
                    anchors { top: retratoVecina.bottom; topMargin: 14 * u; horizontalCenter: retratoVecina.horizontalCenter }
                    text: asomada.datos.titulo
                    color: zonaVecina.containsMouse ? raiz.fg : raiz.atenuado
                    font { family: raiz.fuente; pixelSize: 13 * ut; weight: Font.Medium }
                }
                Text {
                    anchors { verticalCenter: retratoVecina.verticalCenter; horizontalCenter: retratoVecina.horizontalCenter }
                    // del lado del retrato central, en el hueco del pentagrama
                    anchors.horizontalCenterOffset: -modelData * 74 * u
                    text: modelData < 0 ? "󰅁" : "󰅂"
                    color: raiz.rubor
                    opacity: zonaVecina.containsMouse ? 1 : 0.7
                    font { family: raiz.fuente; pixelSize: 22 * u }
                }
                MouseArea {
                    id: zonaVecina
                    x: (modelData < 0 ? -70 : -90) * u
                    y: -62 * u
                    width: 160 * u
                    height: 150 * u
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: raiz.cambiarUsuario(modelData)
                }
            }
        }

        // El retrato de quien entra
        Retrato {
            id: retratoCentral
            x: -Math.round(lado / 2)
            y: -Math.round(lado / 2)
            lado: raiz.diametro
            foto: raiz.actual.foto
            letra: raiz.actual.letra
        }
        // Al cambiar de cuenta, el retrato entra con un pequeño salto
        SequentialAnimation {
            id: cambio
            ParallelAnimation {
                NumberAnimation { target: retratoCentral; property: "scale"; from: 0.82; to: 1; duration: 260; easing.type: Easing.OutBack }
                NumberAnimation { target: retratoCentral; property: "opacity"; from: 0.2; to: 1; duration: 200 }
                NumberAnimation { target: rotulo; property: "opacity"; from: 0; to: 1; duration: 260 }
            }
        }
    }

    // El pulso del ecualizador y del anillo. En reposo va despacio (6 veces por segundo) y
    // sin animaciones intermedias: cada cambio obliga a redibujar la pantalla entera, y un
    // inicio de sesión que redibuja 60 veces por segundo sin que pase nada gasta batería y va
    // a tirones si el equipo dibuja sin tarjeta gráfica. Con cada tecla acelera un momento
    Timer {
        interval: raiz.energia > 0 ? 50 : 160
        running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            var ahora = new Date()
            // el anillo avanza a saltos de un segundo, como un segundero: así su lienzo se
            // repinta una vez por segundo y no en cada pulso
            anillo.vuelta = ahora.getSeconds() / 60
            raiz.compas += interval / 1000
            var n = raiz.barras, t = raiz.compas, e = raiz.energia, v = new Array(n)
            for (var i = 0; i <= n / 2; i++) {
                var a = i / n * 2 * Math.PI
                var calma = 0.11 + 0.07 * Math.sin(a * 3 + t * 1.3) + 0.05 * Math.sin(a * 7 - t * 0.8)
                var nivel = Math.max(0.02, calma + e * (0.25 + 0.75 * Math.random()))
                v[i] = nivel
                v[(n - i) % n] = nivel      // simétrico a izquierda y derecha
            }
            raiz.niveles = v
            raiz.energia = e > 0.03 ? e * 0.88 : 0
        }
    }

    // ── Nombre ──
    Column {
        id: rotulo
        x: raiz.cx - width / 2
        y: raiz.cy + raiz.radioBarras + 66 * u + (1 - raiz.aparece(2)) * 18 * u
        width: 760 * u
        spacing: 4 * u
        opacity: raiz.aparece(2)
        Text {
            // el espaciado entre letras también va tras la última: se compensa para centrar
            anchors { horizontalCenter: parent.horizontalCenter; horizontalCenterOffset: 2.5 * u }
            text: raiz.manual ? "entrar con" : raiz.saludo()
            color: raiz.rosa
            font { family: raiz.fuente; pixelSize: 14 * ut; weight: Font.Bold; letterSpacing: 5 * u; capitalization: Font.AllUppercase }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: raiz.actual.titulo
            color: raiz.brillante
            font { family: raiz.fuente; pixelSize: 40 * u; weight: Font.ExtraBold }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            // el nombre de la cuenta (el equipo ya está en la esquina)
            visible: !raiz.manual
            text: "@" + raiz.actual.nombre
            color: raiz.atenuado
            font { family: raiz.fuente; pixelSize: 14 * ut; weight: Font.Medium }
        }
    }

    // ── Campos ──
    Column {
        id: campos
        x: raiz.cx - width / 2 + desplazamiento
        y: rotulo.y + rotulo.height + 26 * u
        width: 430 * u
        spacing: 12 * u
        opacity: raiz.aparece(3)
        property real desplazamiento: 0

        // Contraseña incorrecta: el campo dice que no con la cabeza
        SequentialAnimation {
            id: temblor
            NumberAnimation { target: campos; property: "desplazamiento"; to: -14 * u; duration: 50 }
            NumberAnimation { target: campos; property: "desplazamiento"; to: 12 * u; duration: 70 }
            NumberAnimation { target: campos; property: "desplazamiento"; to: -8 * u; duration: 70 }
            NumberAnimation { target: campos; property: "desplazamiento"; to: 5 * u; duration: 60 }
            NumberAnimation { target: campos; property: "desplazamiento"; to: 0; duration: 60 }
        }

        // «Otra cuenta»: escribir el nombre de una cuenta que no sale en la lista
        Rectangle {
            id: campoUsuario
            visible: raiz.manual
            width: parent.width
            height: 54 * u
            radius: height / 2
            color: raiz.cristal
            border { width: 1.5 * u; color: usuario.activeFocus ? raiz.carmesi : raiz.bordeVino }
            // debajo del texto (va antes): un clic en el borde del campo le da el foco, y sobre
            // el texto manda el propio TextInput, que coloca el cursor y deja seleccionar
            MouseArea { anchors.fill: parent; cursorShape: Qt.IBeamCursor; onClicked: usuario.forceActiveFocus() }
            Text {
                id: iconoUsuario
                anchors { left: parent.left; leftMargin: 22 * u; verticalCenter: parent.verticalCenter }
                text: "󰀄"
                color: usuario.activeFocus ? raiz.rosa : raiz.atenuado
                font { family: raiz.fuente; pixelSize: 20 * u }
            }
            TextInput {
                id: usuario
                anchors { left: iconoUsuario.right; right: parent.right; verticalCenter: parent.verticalCenter }
                anchors { leftMargin: 14 * u; rightMargin: 24 * u }
                color: raiz.brillante
                selectionColor: raiz.vino
                selectedTextColor: raiz.brillante
                clip: true
                font { family: raiz.fuente; pixelSize: 17 * u; weight: Font.Medium }
                cursorDelegate: Rectangle {
                    width: 2 * u
                    color: raiz.carmesi
                    visible: usuario.activeFocus
                }
                KeyNavigation.tab: clave
                KeyNavigation.backtab: clave
                Keys.onUpPressed: raiz.cambiarUsuario(-1)
                Keys.onDownPressed: raiz.cambiarUsuario(1)
                Keys.onLeftPressed: function (event) { if (usuario.text.length === 0) raiz.cambiarUsuario(-1); else event.accepted = false }
                Keys.onRightPressed: function (event) { if (usuario.text.length === 0) raiz.cambiarUsuario(1); else event.accepted = false }
                Keys.onReturnPressed: clave.forceActiveFocus()
                Keys.onEnterPressed: clave.forceActiveFocus()
            }
            Text {
                anchors.fill: usuario
                verticalAlignment: Text.AlignVCenter
                visible: usuario.text.length === 0
                text: "nombre de usuario"
                color: raiz.atenuado
                font { family: raiz.fuente; pixelSize: 16 * u; weight: Font.Medium }
            }
        }

        // Contraseña: un pentagrama en el que cada tecla deja una nota. La altura de cada nota
        // sale de su posición, no de la letra: no cuenta nada de la contraseña
        Rectangle {
            id: campoClave
            width: parent.width
            height: 58 * u
            radius: height / 2
            color: raiz.cristal
            border { width: 1.5 * u; color: raiz.fallo ? raiz.amarillo : clave.activeFocus ? raiz.carmesi : raiz.bordeVino }

            readonly property real paso: 4 * u          // media distancia entre líneas
            readonly property var alturas: [1, -2, 3, 0, -3, 2, -1, 4, -4, 1, 3, -2, 0, 2, -3, 4, -1, -4]

            Text {
                id: candado
                anchors { left: parent.left; leftMargin: 22 * u; verticalCenter: parent.verticalCenter }
                text: "󰌾"
                color: clave.activeFocus ? raiz.rosa : raiz.atenuado
                font { family: raiz.fuente; pixelSize: 19 * u }
            }

            Item {
                id: pauta
                anchors { left: candado.right; right: tocar.left; top: parent.top; bottom: parent.bottom }
                anchors { leftMargin: 14 * u; rightMargin: 12 * u }
                clip: true

                Repeater {
                    model: 5
                    Rectangle {
                        // con el campo vacío empieza tras «contraseña», para no tacharla
                        x: clave.text.length > 0 ? 0 : ayuda.width + 12 * u
                        width: pauta.width - x
                        height: Math.max(1, Math.round(u))
                        y: pauta.height / 2 + (index - 2) * 2 * campoClave.paso - height / 2
                        color: raiz.rubor
                        opacity: clave.text.length > 0 ? 0.26 : 0.12
                        Behavior on opacity { NumberAnimation { duration: 200 } }
                    }
                }
                Text {
                    id: ayuda
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                    visible: clave.text.length === 0
                    text: "contraseña"
                    color: raiz.atenuado
                    font { family: raiz.fuente; pixelSize: 16 * u; weight: Font.Medium }
                }
                Row {
                    id: notas
                    height: parent.height
                    // si no caben, se ven las últimas
                    x: Math.min(4 * u, pauta.width - width - 12 * u)
                    Repeater {
                        model: ListModel { id: melodia }
                        Item {
                            id: nota
                            width: 17 * u
                            height: notas.height
                            // al borrarse una nota su índice pasa a -1 un instante
                            readonly property int altura: index >= 0 ? campoClave.alturas[index % campoClave.alturas.length] : 0
                            readonly property bool haciaAbajo: altura > 0
                            readonly property color tinta: raiz.mezcla(raiz.brillante, raiz.rubor, (index % 4) / 4)
                            Item {
                                id: cuerpo
                                x: nota.width / 2
                                y: nota.height / 2 - nota.altura * campoClave.paso
                                // la plica: hacia arriba en las notas graves, hacia abajo en las agudas
                                Rectangle {
                                    width: 1.6 * u
                                    height: 21 * u
                                    color: nota.tinta
                                    x: nota.haciaAbajo ? -5.6 * u : 4.2 * u
                                    y: nota.haciaAbajo ? 0 : -height
                                }
                                // la cabeza
                                Rectangle {
                                    width: 11.5 * u
                                    height: 8.4 * u
                                    radius: height / 2
                                    x: -width / 2
                                    y: -height / 2
                                    rotation: -22
                                    color: nota.tinta
                                }
                                NumberAnimation on scale { from: 0.2; to: 1; duration: 180; easing.type: Easing.OutBack }
                                NumberAnimation on opacity { from: 0; to: 1; duration: 120 }
                            }
                        }
                    }
                    // el cursor, detrás de la última nota
                    Item {
                        width: 8 * u
                        height: notas.height
                        Rectangle {
                            anchors.centerIn: parent
                            width: 2 * u
                            height: 26 * u
                            radius: u
                            color: raiz.carmesi
                            visible: clave.activeFocus && clave.text.length > 0
                            opacity: parpadeo.encendido ? 1 : 0.15
                            Timer {
                                id: parpadeo
                                property bool encendido: true
                                interval: 530; repeat: true
                                running: clave.activeFocus && clave.text.length > 0
                                onTriggered: encendido = !encendido
                            }
                        }
                    }
                }
            }

            // El texto de verdad no se ve: lo que se ve son las notas
            TextInput {
                id: clave
                anchors.fill: pauta
                opacity: 0
                echoMode: TextInput.Password
                cursorVisible: false
                enabled: !raiz.dentro
                onTextChanged: {
                    while (melodia.count < text.length) melodia.append({})
                    while (melodia.count > text.length) melodia.remove(melodia.count - 1)
                    if (text.length > 0) {
                        raiz.energia = Math.min(1.5, raiz.energia + 0.65)
                        if (raiz.fallo) { raiz.fallo = false; raiz.aviso = "" }
                    }
                }
                KeyNavigation.tab: raiz.manual ? usuario : clave
                KeyNavigation.backtab: raiz.manual ? usuario : clave
                // Flechas arriba/abajo, o izquierda/derecha con el campo vacío: cambiar de cuenta
                Keys.onUpPressed: raiz.cambiarUsuario(-1)
                Keys.onDownPressed: raiz.cambiarUsuario(1)
                Keys.onLeftPressed: if (clave.text.length === 0) raiz.cambiarUsuario(-1)
                Keys.onRightPressed: if (clave.text.length === 0) raiz.cambiarUsuario(1)
                Keys.onEscapePressed: clave.text = ""
                // El cursor de verdad, siempre al final: el que se ve está tras la última nota,
                // y si Inicio o una flecha lo movieran se escribiría en medio sin notarlo. Con
                // texto seleccionado no se toca: Ctrl+Retroceso borra seleccionando primero, y
                // devolver el cursor en ese instante desharía la selección sin borrar nada
                function alFinal() {
                    if (selectedText.length === 0 && cursorPosition !== text.length)
                        cursorPosition = text.length
                }
                onCursorPositionChanged: alFinal()
                onSelectedTextChanged: alFinal()
                Keys.onReturnPressed: raiz.entrar()
                Keys.onEnterPressed: raiz.entrar()
            }
            MouseArea { anchors.fill: pauta; cursorShape: Qt.IBeamCursor; onClicked: clave.forceActiveFocus() }

            // Entrar es darle a reproducir
            Rectangle {
                id: tocar
                anchors { right: parent.right; rightMargin: 7 * u; verticalCenter: parent.verticalCenter }
                width: parent.height - 14 * u
                height: width
                radius: width / 2
                gradient: Degradado {}
                scale: zonaTocar.pressed ? 0.92 : zonaTocar.containsMouse ? 1.07 : 1
                Behavior on scale { NumberAnimation { duration: 120 } }
                Text {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: u
                    text: "󰐊"
                    color: raiz.bg
                    font { family: raiz.fuente; pixelSize: 24 * u }
                }
                MouseArea {
                    id: zonaTocar
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: raiz.entrar()
                }
            }
        }

        // Mensaje: instrucciones, Bloq Mayús o error
        Text {
            id: mensaje
            width: parent.width + 200 * u
            x: -100 * u + font.letterSpacing / 2
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            readonly property bool mayusculas: raiz.aviso === "" && keyboard.capsLock
            text: raiz.aviso !== "" ? raiz.aviso
                : mayusculas ? "󰪛  Bloq Mayús activado"
                : raiz.cuentas > 1 ? "Enter para entrar  ·  ← → cambia de cuenta"
                : "Enter para entrar"
            color: (raiz.fallo || mayusculas) ? raiz.amarillo : raiz.dentro ? raiz.rubor : raiz.atenuado
            font { family: raiz.fuente; pixelSize: 13 * ut; weight: Font.Medium; letterSpacing: raiz.dentro ? 3 * u : 0 }
        }

        // Con una sola cuenta no hay vecinas a los lados: el paso a «otra cuenta» va aquí
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: raiz.cuentas === 1
            text: raiz.manual ? "󰅁  volver a " + raiz.ficha(0).titulo : "󰀙  otra cuenta"
            color: zonaOtra.containsMouse ? raiz.rubor : raiz.atenuado
            opacity: zonaOtra.containsMouse ? 1 : 0.75
            font { family: raiz.fuente; pixelSize: 13 * ut; weight: Font.Medium }
            MouseArea {
                id: zonaOtra
                anchors { fill: parent; margins: -8 * u }
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: raiz.cambiarUsuario(1)
            }
        }
    }

    // ── Esquina superior izquierda: la insignia テト y el nombre del equipo ──
    Row {
        x: 24 * u
        y: 20 * u
        spacing: 8 * u
        opacity: raiz.aparece(4)
        Rectangle {
            height: 38 * u
            width: textoInsignia.implicitWidth + 30 * u
            radius: height / 2
            gradient: Degradado {}
            Text {
                id: textoInsignia
                anchors.centerIn: parent
                text: "テト"
                color: raiz.bg
                font { family: raiz.fuente; pixelSize: 15 * u; weight: Font.ExtraBold }
            }
        }
        Isla {
            visible: equipo.text !== ""
            width: equipo.implicitWidth + 32 * u
            Text {
                id: equipo
                anchors.centerIn: parent
                text: sddm.hostName
                color: raiz.fg
                font { family: raiz.fuente; pixelSize: 13 * ut; weight: Font.Bold }
            }
        }
    }

    // ── Esquina superior derecha: energía ──
    Row {
        anchors { right: parent.right; rightMargin: 24 * u }
        y: 20 * u
        spacing: 8 * u
        opacity: raiz.aparece(4)
        layoutDirection: Qt.RightToLeft
        Repeater {
            model: [
                { icono: "󰐥", titulo: "Apagar", accion: "apagar", activo: sddm.canPowerOff },
                { icono: "󰜉", titulo: "Reiniciar", accion: "reiniciar", activo: sddm.canReboot },
                { icono: "󰤄", titulo: "Suspender", accion: "suspender", activo: sddm.canSuspend }
            ]
            delegate: Isla {
                id: orbe
                visible: modelData.activo
                // al pasar el cursor, el orbe se abre y dice lo que hace
                width: zonaOrbe.containsMouse ? rotuloOrbe.implicitWidth + 58 * u : height
                border.color: zonaOrbe.containsMouse ? raiz.carmesi : raiz.bordeVino
                clip: true
                Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                Text {
                    id: rotuloOrbe
                    anchors { left: parent.left; leftMargin: 18 * u; verticalCenter: parent.verticalCenter }
                    text: modelData.titulo
                    color: raiz.brillante
                    opacity: zonaOrbe.containsMouse ? 1 : 0
                    font { family: raiz.fuente; pixelSize: 13 * ut; weight: Font.Bold }
                }
                Text {
                    anchors { right: parent.right; rightMargin: (orbe.height - width) / 2; verticalCenter: parent.verticalCenter }
                    width: 18 * u
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData.icono
                    color: zonaOrbe.containsMouse ? raiz.carmesi : raiz.rubor
                    font { family: raiz.fuente; pixelSize: 18 * u }
                }
                MouseArea {
                    id: zonaOrbe
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (modelData.accion === "suspender") sddm.suspend()
                        else if (modelData.accion === "reiniciar") sddm.reboot()
                        else sddm.powerOff()
                    }
                }
            }
        }
    }

    // ── Esquina inferior izquierda: sesión y distribución del teclado ──
    Row {
        x: 24 * u
        anchors { bottom: parent.bottom; bottomMargin: 22 * u }
        spacing: 8 * u
        opacity: raiz.aparece(4)

        // Nombre de la sesión elegida: sessionModel tampoco deja leer sus filas desde fuera
        Repeater {
            id: sesiones
            model: sessionModel
            delegate: Item { visible: false; width: 0; height: 0; readonly property string nombre: model.name }
        }
        Isla {
            id: islaSesion
            readonly property bool varias: sesiones.count > 1
            visible: sesiones.count > 0
            width: filaSesion.implicitWidth + 34 * u
            border.color: zonaSesion.containsMouse && varias ? raiz.carmesi : raiz.bordeVino
            Row {
                id: filaSesion
                anchors.centerIn: parent
                spacing: 10 * u
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "󰍹"
                    color: raiz.rubor
                    font { family: raiz.fuente; pixelSize: 16 * u }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: (raiz.sesion >= 0 && raiz.sesion < sesiones.count && sesiones.itemAt(raiz.sesion))
                        ? sesiones.itemAt(raiz.sesion).nombre : "sesión"
                    color: raiz.fg
                    font { family: raiz.fuente; pixelSize: 13 * ut; weight: Font.Bold }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: islaSesion.varias
                    text: "󰅂"
                    color: raiz.atenuado
                    font { family: raiz.fuente; pixelSize: 15 * u }
                }
            }
            MouseArea {
                id: zonaSesion
                anchors.fill: parent
                enabled: islaSesion.varias
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: raiz.sesion = (raiz.sesion + 1) % sesiones.count
            }
        }
        Isla {
            readonly property var lista: (typeof keyboard.layouts !== "undefined" && keyboard.layouts) ? keyboard.layouts : []
            readonly property var actual: (lista.length > 0 && keyboard.currentLayout >= 0 && keyboard.currentLayout < lista.length)
                ? lista[keyboard.currentLayout] : null
            visible: actual !== null && actual.shortName !== undefined && actual.shortName !== ""
            width: filaTeclado.implicitWidth + 34 * u
            Row {
                id: filaTeclado
                anchors.centerIn: parent
                spacing: 10 * u
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "󰌌"
                    color: raiz.rubor
                    font { family: raiz.fuente; pixelSize: 16 * u }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: parent.parent.actual ? parent.parent.actual.shortName : ""
                    color: raiz.fg
                    font { family: raiz.fuente; pixelSize: 13 * ut; weight: Font.Bold }
                }
            }
        }
    }

    // ── Esquina inferior derecha: la firma, como en el fondo del escritorio ──
    Column {
        anchors { right: parent.right; rightMargin: 30 * u; bottom: parent.bottom; bottomMargin: 26 * u }
        spacing: 5 * u
        opacity: raiz.aparece(4)
        Text {
            anchors.right: parent.right
            text: "KASANE TETO  ×  GRUVBOX"
            color: raiz.atenuado
            opacity: 0.62
            font { family: raiz.fuente; pixelSize: 13 * ut; weight: Font.Bold; letterSpacing: 2 * u }
        }
        Text {
            anchors.right: parent.right
            text: "󰎇 0401 · テト"
            color: raiz.carmesi
            opacity: 0.78
            font { family: raiz.fuente; pixelSize: 13 * ut; weight: Font.Bold; letterSpacing: u }
        }
    }

    NumberAnimation { id: telon; target: raiz; property: "escena"; from: 0; to: 1.6; duration: 1300; easing.type: Easing.OutCubic }

    Component.onCompleted: {
        // Empieza en la última cuenta que entró; sin lista (o vacía), a escribir el nombre a mano
        if (fichas.count > 0) {
            raiz.elegido = (userModel.lastIndex >= 0 && userModel.lastIndex < fichas.count) ? userModel.lastIndex : 0
            clave.forceActiveFocus()
        } else {
            raiz.manual = true
            usuario.forceActiveFocus()
        }
        telon.start()
    }
}
