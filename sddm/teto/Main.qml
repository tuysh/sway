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

    property int sesion: sessionModel.lastIndex
    property string aviso: ""
    property bool fallo: false
    property bool dentro: false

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
        if (raiz.dentro) return
        raiz.fallo = false
        raiz.aviso = "Comprobando…"
        sddm.login(raiz.manual ? usuario.text : raiz.actual.nombre, clave.text, raiz.sesion)
    }

    // Pasa a la cuenta anterior o siguiente; después de la última va «otra cuenta»
    function cambiarUsuario(paso) {
        var n = cuentas + 1
        var pos = ((manual ? cuentas : elegido) + paso + n) % n
        elegir(pos)
    }
    function elegir(pos) {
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
            raiz.dentro = true
            raiz.fallo = false
            raiz.aviso = "que empiece la canción"
            raiz.energia = 1.6
        }
        function onLoginFailed() {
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

        // Solo sirve para saber si la foto carga
        Image {
            id: medidor
            source: retrato.origen
            sourceSize: retrato.carga
            autoTransform: true
            fillMode: Image.PreserveAspectCrop
            asynchronous: false
            visible: false
        }

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            visible: !retrato.conFoto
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
        Repeater {
            model: retrato.conFoto ? retrato.filas - 1 : 0
            Item {
                readonly property real radio: retrato.filas / 2 - 1
                // distancia al centro del borde más lejano de la tira (mide 2 px: se pisa con la
                // siguiente para que no se abran rendijas mientras el retrato cambia de tamaño)
                readonly property real lejos: Math.max(Math.abs(index - retrato.filas / 2), Math.abs(index + 2 - retrato.filas / 2))
                readonly property real media: Math.sqrt(Math.max(0, radio * radio - lejos * lejos))
                x: Math.round(retrato.filas / 2 - media)
                y: index
                width: Math.round(2 * media)
                height: 2
                clip: true
                visible: width > 0
                Image {
                    x: -parent.x
                    y: -parent.y
                    width: retrato.filas
                    height: retrato.filas
                    source: retrato.origen
                    sourceSize: retrato.carga
                    autoTransform: true
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: false
                }
            }
        }
        Rectangle {
            anchors.centerIn: parent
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

        Canvas {
            id: cifras
            anchors { top: parent.top; horizontalCenter: parent.horizontalCenter }
            width: parent.width
            height: 190 * u
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                var px = Math.round(150 * u)
                // «bold» y no un número: Qt 5 mide el peso de 0 a 99 y Qt 6 de 1 a 1000
                ctx.font = "bold " + px + "px \"" + raiz.fuente + "\""
                ctx.textBaseline = "alphabetic"
                ctx.textAlign = "left"
                var ancho = ctx.measureText("0").width
                var x0 = (width - ancho * 5) / 2
                var base = height * 0.5 + px * 0.36
                var g = ctx.createLinearGradient(x0, 0, x0 + ancho * 5, 0)
                g.addColorStop(0, raiz.carmesi)
                g.addColorStop(0.6, raiz.rosa)
                g.addColorStop(1, raiz.rubor)
                ctx.shadowColor = Qt.rgba(0.91, 0.29, 0.44, 0.42)
                ctx.shadowBlur = 34 * u
                ctx.fillStyle = g
                ctx.fillText(reloj.horas, x0, base)
                ctx.fillText(reloj.minutos, x0 + ancho * 3, base)
                // los dos puntos laten con los segundos
                ctx.globalAlpha = reloj.pulso ? 1 : 0.35
                ctx.fillText(":", x0 + ancho * 2, base - px * 0.04)
            }
        }
        Text {
            id: fecha
            anchors { top: cifras.bottom; topMargin: -8 * u; horizontalCenter: parent.horizontalCenter }
            color: raiz.fg
            opacity: 0.92
            font { family: raiz.fuente; pixelSize: 17 * u; weight: Font.Medium; letterSpacing: 5 * u; capitalization: Font.AllUppercase }
        }
        Timer {
            interval: 1000; running: true; repeat: true; triggeredOnStart: true
            onTriggered: {
                var ahora = new Date()
                reloj.horas = Qt.formatTime(ahora, "HH")
                reloj.minutos = Qt.formatTime(ahora, "mm")
                reloj.pulso = ahora.getSeconds() % 2 === 0
                fecha.text = ahora.toLocaleDateString(Qt.locale("es_MX"), "dddd  ·  d 'de' MMMM")
                cifras.requestPaint()
            }
        }
        Connections {
            target: raiz
            function onFuenteChanged() { cifras.requestPaint() }
            function onUChanged() { cifras.requestPaint() }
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
                    Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutQuad } }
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
                ctx.shadowColor = raiz.carmesi
                ctx.shadowBlur = 12 * u
                ctx.fillStyle = raiz.brillante
                ctx.beginPath()
                ctx.arc(c + r * Math.cos(fin), c + r * Math.sin(fin), 5 * u, 0, 2 * Math.PI)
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
                opacity: zonaVecina.containsMouse ? 0.95 : 0.50
                scale: zonaVecina.containsMouse ? 1.06 : 1
                Behavior on opacity { NumberAnimation { duration: 160 } }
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
                    border { width: 1.5 * u; color: Qt.rgba(0.95, 0.65, 0.78, 0.55) }
                }
                Text {
                    anchors { top: retratoVecina.bottom; topMargin: 14 * u; horizontalCenter: retratoVecina.horizontalCenter }
                    text: asomada.datos.titulo
                    color: raiz.fg
                    font { family: raiz.fuente; pixelSize: 13 * u; weight: Font.Medium }
                }
                Text {
                    anchors { verticalCenter: retratoVecina.verticalCenter; horizontalCenter: retratoVecina.horizontalCenter }
                    anchors.horizontalCenterOffset: modelData * 74 * u
                    text: modelData < 0 ? "󰅁" : "󰅂"
                    color: raiz.rubor
                    font { family: raiz.fuente; pixelSize: 22 * u }
                }
                MouseArea {
                    id: zonaVecina
                    x: -70 * u
                    y: -62 * u
                    width: 140 * u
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

    // El pulso del ecualizador y del anillo
    Timer {
        interval: 100; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            var ahora = new Date()
            anillo.vuelta = (ahora.getSeconds() + ahora.getMilliseconds() / 1000) / 60
            raiz.compas += 0.1
            var n = raiz.barras, t = raiz.compas, e = raiz.energia, v = new Array(n)
            for (var i = 0; i <= n / 2; i++) {
                var a = i / n * 2 * Math.PI
                var calma = 0.11 + 0.07 * Math.sin(a * 3 + t * 1.3) + 0.05 * Math.sin(a * 7 - t * 0.8)
                var nivel = Math.max(0.02, calma + e * (0.25 + 0.75 * Math.random()))
                v[i] = nivel
                v[(n - i) % n] = nivel      // simétrico a izquierda y derecha
            }
            raiz.niveles = v
            raiz.energia = e > 0.02 ? e * 0.80 : 0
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
            anchors.horizontalCenter: parent.horizontalCenter
            text: raiz.manual ? "entrar con" : raiz.saludo()
            color: raiz.rosa
            font { family: raiz.fuente; pixelSize: 14 * u; weight: Font.Bold; letterSpacing: 5 * u; capitalization: Font.AllUppercase }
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
            visible: !raiz.manual
            text: raiz.actual.nombre + (sddm.hostName ? "  ·  " + sddm.hostName : "")
            color: raiz.atenuado
            font { family: raiz.fuente; pixelSize: 14 * u; weight: Font.Medium }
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
            MouseArea { anchors.fill: parent; cursorShape: Qt.IBeamCursor; onClicked: usuario.forceActiveFocus() }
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
                        width: pauta.width
                        height: Math.max(1, Math.round(u))
                        y: pauta.height / 2 + (index - 2) * 2 * campoClave.paso - height / 2
                        color: raiz.rubor
                        opacity: clave.text.length > 0 ? 0.26 : 0.12
                        Behavior on opacity { NumberAnimation { duration: 200 } }
                    }
                }
                Text {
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
                            readonly property int altura: campoClave.alturas[index % campoClave.alturas.length]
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
                            SequentialAnimation on opacity {
                                loops: Animation.Infinite
                                NumberAnimation { to: 0.15; duration: 520 }
                                NumberAnimation { to: 1; duration: 520 }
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
                Keys.onLeftPressed: function (event) { if (clave.text.length === 0) raiz.cambiarUsuario(-1); else event.accepted = false }
                Keys.onRightPressed: function (event) { if (clave.text.length === 0) raiz.cambiarUsuario(1); else event.accepted = false }
                Keys.onEscapePressed: clave.text = ""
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
            x: -100 * u
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            readonly property bool mayusculas: raiz.aviso === "" && keyboard.capsLock
            text: raiz.aviso !== "" ? raiz.aviso
                : mayusculas ? "󰪛  Bloq Mayús activado"
                : raiz.cuentas > 1 ? "Enter para entrar  ·  ← → cambia de cuenta"
                : "Enter para entrar"
            color: (raiz.fallo || mayusculas) ? raiz.amarillo : raiz.dentro ? raiz.rubor : raiz.atenuado
            font { family: raiz.fuente; pixelSize: 13 * u; weight: Font.Medium; letterSpacing: raiz.dentro ? 3 * u : 0 }
        }

        // Con una sola cuenta no hay vecinas a los lados: el paso a «otra cuenta» va aquí
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: raiz.cuentas === 1
            text: raiz.manual ? "󰅁  volver a " + raiz.ficha(0).titulo : "󰀙  otra cuenta"
            color: zonaOtra.containsMouse ? raiz.rubor : raiz.atenuado
            opacity: zonaOtra.containsMouse ? 1 : 0.75
            font { family: raiz.fuente; pixelSize: 13 * u; weight: Font.Medium }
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
                font { family: raiz.fuente; pixelSize: 13 * u; weight: Font.Bold }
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
                    font { family: raiz.fuente; pixelSize: 13 * u; weight: Font.Bold }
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
                    font { family: raiz.fuente; pixelSize: 13 * u; weight: Font.Bold }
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
                    font { family: raiz.fuente; pixelSize: 13 * u; weight: Font.Bold }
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
            font { family: raiz.fuente; pixelSize: 13 * u; weight: Font.Bold; letterSpacing: 2 * u }
        }
        Text {
            anchors.right: parent.right
            text: "󰎇 0401 · テト"
            color: raiz.carmesi
            opacity: 0.78
            font { family: raiz.fuente; pixelSize: 13 * u; weight: Font.Bold; letterSpacing: u }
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
