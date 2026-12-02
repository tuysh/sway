// 重音テト × Gruvbox — pantalla de inicio de sesión (tema de SDDM)
// Repite el escritorio: arriba la barra (insignia テト, reloj, energía) y en el centro una
// tarjeta como la ventana de rofi, con los usuarios del equipo para elegir (como en GNOME). Solo usa QtQuick básico, así que sirve con Qt 5.15 y Qt 6.
// Probar sin cerrar sesión:  sddm-greeter-qt6 --test-mode --theme sddm/teto
import QtQuick 2.15

Rectangle {
    id: raiz
    width: 1920
    height: 1080
    color: bg

    // Paleta (la misma de waybar, rofi y GTK)
    readonly property color bg: "#1d2021"
    readonly property color bg2: "#32302f"
    readonly property color linea: "#504945"
    readonly property color fg: "#ebdbb2"
    readonly property color brillante: "#fbf1c7"
    readonly property color atenuado: "#a89984"
    readonly property color carmesi: "#e84a6f"
    readonly property color rosa: "#f4708e"
    readonly property color rubor: "#f2a6c8"
    readonly property color vino: "#a92f50"
    readonly property color amarillo: "#fabd2f"

    // Todo se dibuja para 1080 px de alto y se escala con la pantalla
    readonly property real u: Math.max(0.8, height / 1080)
    property int sesion: sessionModel.lastIndex
    property string aviso: ""
    property bool fallo: false

    // Usuarios: SDDM los detecta (cuentas normales del equipo) y los da en userModel.
    // «elegido» es la posición en esa lista; «manual» es la ficha «Otro…», para escribir el nombre
    property int elegido: -1
    property bool manual: false
    property string nombreElegido: ""

    // La fuente va dentro del tema (la copia scripts/login.sh): el usuario «sddm» no ve
    // las fuentes de ~/.local/share/fonts
    FontLoader { id: mono; source: "fuentes/JetBrainsMonoNerdFont-Bold.ttf" }
    readonly property string fuente: mono.status === FontLoader.Ready ? mono.name : "JetBrainsMono Nerd Font"

    function entrar() {
        raiz.fallo = false
        raiz.aviso = "Comprobando…"
        sddm.login(raiz.manual ? usuario.text : raiz.nombreElegido, clave.text, raiz.sesion)
    }

    // Pasa al usuario anterior o siguiente; después del último va «Otro…»
    function cambiarUsuario(paso) {
        var n = fichas.count
        var pos = raiz.manual ? n : raiz.elegido
        pos = (pos + paso + n + 1) % (n + 1)
        raiz.fallo = false
        raiz.aviso = ""
        if (pos === n) {
            raiz.elegido = -1
            raiz.manual = true
            usuario.entrada.forceActiveFocus()
        } else {
            raiz.manual = false
            raiz.elegido = pos
            clave.entrada.forceActiveFocus()
        }
    }

    Connections {
        target: sddm
        function onLoginSucceeded() { raiz.fallo = false; raiz.aviso = "Bienvenida de vuelta ♪" }
        function onLoginFailed() {
            clave.text = ""
            raiz.fallo = true
            raiz.aviso = "Contraseña incorrecta"
            clave.entrada.forceActiveFocus()
        }
        function onInformationMessage(message) { raiz.fallo = true; raiz.aviso = message }
    }

    // ── Fondo: la partitura en blanco (fondos/teto-login.png), con un velo suave ──
    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl(config.background)
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
    }
    Rectangle { anchors.fill: parent; color: raiz.bg; opacity: 0.12 }

    // Degradado de la insignia テト (carmesí → rosa → rubor)
    component Degradado: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0.0; color: raiz.carmesi }
        GradientStop { position: 0.6; color: raiz.rosa }
        GradientStop { position: 1.0; color: raiz.rubor }
    }

    // ── Barra superior, con las medidas de waybar: 36 px de alto, 8 arriba, 12 a los lados ──
    Item {
        id: barra
        anchors { top: parent.top; left: parent.left; right: parent.right }
        anchors { topMargin: 8 * u; leftMargin: 12 * u; rightMargin: 12 * u }
        height: 36 * u

        // Insignia
        Rectangle {
            id: insignia
            anchors.left: parent.left
            height: parent.height
            width: textoInsignia.implicitWidth + 28 * u
            radius: 14 * u
            gradient: Degradado {}
            Text {
                id: textoInsignia
                anchors.centerIn: parent
                text: "テト"
                color: raiz.bg
                font { family: raiz.fuente; pixelSize: 14 * u; weight: Font.Black }
            }
        }
        // Nombre del equipo, donde irían los espacios de trabajo
        Rectangle {
            visible: equipo.text !== ""
            anchors { left: insignia.right; leftMargin: 8 * u }
            height: parent.height
            width: equipo.implicitWidth + 28 * u
            radius: 14 * u
            color: Qt.rgba(0.114, 0.125, 0.129, 0.94)
            border { width: 1; color: Qt.rgba(0.663, 0.184, 0.314, 0.55) }
            Text {
                id: equipo
                anchors.centerIn: parent
                text: sddm.hostName
                color: raiz.atenuado
                font { family: raiz.fuente; pixelSize: 13 * u; weight: Font.DemiBold }
            }
        }

        // Reloj: fecha oscura + hora en degradado (diseño «cinta»)
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            height: parent.height
            spacing: -14 * u
            Rectangle {
                height: parent.height
                width: fecha.implicitWidth + 44 * u
                radius: 14 * u
                color: Qt.rgba(0.114, 0.125, 0.129, 0.94)
                Text {
                    id: fecha
                    anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 16 * u }
                    color: raiz.fg
                    font { family: raiz.fuente; pixelSize: 13 * u; weight: Font.DemiBold }
                }
            }
            Rectangle {
                height: parent.height
                width: hora.implicitWidth + 34 * u
                radius: 14 * u
                gradient: Degradado {}
                Text {
                    id: hora
                    anchors.centerIn: parent
                    color: raiz.bg
                    font { family: raiz.fuente; pixelSize: 14 * u; weight: Font.Black }
                }
            }
        }
        Timer {
            interval: 1000; running: true; repeat: true; triggeredOnStart: true
            onTriggered: {
                var ahora = new Date()
                hora.text = "♪ " + Qt.formatTime(ahora, "HH:mm")
                fecha.text = ahora.toLocaleDateString(Qt.locale("es_MX"), "ddd dd MMM").replace(/\./g, "")
            }
        }

        // Energía: orbes de un icono (diseño «orbes»)
        Row {
            anchors.right: parent.right
            height: parent.height
            spacing: 6 * u
            Repeater {
                model: [
                    { icono: "󰤄", titulo: "Suspender", accion: "suspender", activo: sddm.canSuspend },
                    { icono: "󰜉", titulo: "Reiniciar", accion: "reiniciar", activo: sddm.canReboot },
                    { icono: "󰐥", titulo: "Apagar", accion: "apagar", activo: sddm.canPowerOff }
                ]
                delegate: Rectangle {
                    visible: modelData.activo
                    width: barra.height; height: barra.height; radius: height / 2
                    color: Qt.rgba(0.114, 0.125, 0.129, 0.94)
                    border { width: 1; color: orbe.containsMouse ? raiz.carmesi : Qt.rgba(0.663, 0.184, 0.314, 0.55) }
                    Text {
                        anchors.centerIn: parent
                        text: modelData.icono
                        color: orbe.containsMouse ? raiz.carmesi : raiz.rubor
                        font { family: raiz.fuente; pixelSize: 17 * u }
                    }
                    MouseArea {
                        id: orbe
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: { raiz.fallo = false; raiz.aviso = modelData.titulo }
                        onExited: raiz.aviso = ""
                        onClicked: {
                            if (modelData.accion === "suspender") sddm.suspend()
                            else if (modelData.accion === "reiniciar") sddm.reboot()
                            else sddm.powerOff()
                        }
                    }
                }
            }
        }
    }

    // ── Campo de texto como la barra de búsqueda de rofi: insignia + entrada ──
    component Campo: Rectangle {
        id: campo
        property alias text: entrada.text
        property alias entrada: entrada
        property string icono: ""
        property string sugerencia: ""
        property bool oculto: false
        property Item siguiente: null
        signal anterior()
        signal posterior()
        width: parent.width
        height: 46 * u
        radius: 12 * u
        color: raiz.bg2
        border { width: 1; color: entrada.activeFocus ? raiz.carmesi : "transparent" }

        Rectangle {
            id: pildora
            anchors { left: parent.left; verticalCenter: parent.verticalCenter; leftMargin: 6 * u }
            width: 46 * u; height: parent.height - 12 * u
            radius: 9 * u
            gradient: Degradado {}
            Text {
                anchors.centerIn: parent
                text: campo.icono
                color: raiz.bg
                font { family: raiz.fuente; pixelSize: 17 * u }
            }
        }
        TextInput {
            id: entrada
            anchors { left: pildora.right; right: parent.right; verticalCenter: parent.verticalCenter }
            anchors { leftMargin: 12 * u; rightMargin: 14 * u }
            color: raiz.brillante
            selectionColor: raiz.vino
            selectedTextColor: raiz.brillante
            clip: true
            echoMode: campo.oculto ? TextInput.Password : TextInput.Normal
            passwordCharacter: "●"
            font { family: raiz.fuente; pixelSize: 15 * u; weight: Font.Medium; letterSpacing: campo.oculto ? 2 * u : 0 }
            cursorDelegate: Rectangle {
                width: 2 * u; color: raiz.carmesi
                visible: entrada.activeFocus
                SequentialAnimation on opacity {
                    loops: Animation.Infinite; running: entrada.activeFocus
                    NumberAnimation { to: 0; duration: 500 }
                    NumberAnimation { to: 1; duration: 500 }
                }
            }
            KeyNavigation.tab: campo.siguiente
            KeyNavigation.backtab: campo.siguiente
            // Flechas arriba/abajo, o izquierda/derecha con el campo vacío: cambiar de usuario
            Keys.onUpPressed: campo.anterior()
            Keys.onDownPressed: campo.posterior()
            Keys.onLeftPressed: function (event) { if (entrada.text.length === 0) campo.anterior(); else event.accepted = false }
            Keys.onRightPressed: function (event) { if (entrada.text.length === 0) campo.posterior(); else event.accepted = false }
            Keys.onReturnPressed: raiz.entrar()
            Keys.onEnterPressed: raiz.entrar()
        }
        Text {
            anchors.fill: entrada
            verticalAlignment: Text.AlignVCenter
            visible: entrada.text.length === 0
            text: campo.sugerencia
            color: raiz.atenuado
            font { family: raiz.fuente; pixelSize: 15 * u; weight: Font.Medium }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.IBeamCursor; onClicked: entrada.forceActiveFocus() }
    }

    // ── Ficha de usuario: avatar redondo y nombre; la elegida lleva el anillo carmesí ──
    component Ficha: Item {
        id: ficha
        property string titulo: ""
        property string foto: ""
        property string letra: ""
        property bool activa: false
        signal pulsada()
        width: 92 * u
        height: 96 * u
        opacity: activa || zona.containsMouse ? 1 : 0.55
        Behavior on opacity { NumberAnimation { duration: 150 } }

        // avatar: la foto de la cuenta si la hay; si no, la inicial sobre el degradado
        Rectangle {
            id: disco
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 7 * u }
            width: 56 * u; height: width; radius: width / 2
            gradient: Degradado {}
            Text {
                anchors.centerIn: parent
                visible: !retrato.visible
                text: ficha.letra
                color: raiz.bg
                font { family: raiz.fuente; pixelSize: 24 * u; weight: Font.Black }
            }
            // QtQuick básico solo recorta en rectángulo: la foto va en una caja recortada y
            // un aro del color de la tarjeta le tapa las esquinas
            Item {
                anchors.fill: parent
                clip: true
                visible: retrato.status === Image.Ready && retrato.source != ""
                Image {
                    id: retrato
                    anchors.fill: parent
                    // SDDM da un retrato genérico a quien no tiene foto: mejor la inicial
                    source: ficha.foto.indexOf("/faces/.face.icon") === -1 ? ficha.foto : ""
                    visible: parent.visible
                    fillMode: Image.PreserveAspectCrop
                    sourceSize { width: 112 * u; height: 112 * u }
                    smooth: true
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * 1.5; height: width; radius: width / 2
                    color: "transparent"
                    border { width: parent.width * 0.25; color: raiz.bg }
                }
            }
        }
        // anillo de selección, por encima del avatar
        Rectangle {
            id: anillo
            anchors.centerIn: disco
            width: 66 * u; height: width; radius: width / 2
            color: "transparent"
            border { width: 2 * u; color: ficha.activa ? raiz.carmesi : "transparent" }
        }
        Text {
            anchors { top: anillo.bottom; topMargin: 6 * u; left: parent.left; right: parent.right }
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: ficha.titulo
            color: ficha.activa ? raiz.brillante : raiz.atenuado
            font { family: raiz.fuente; pixelSize: 12 * u; weight: ficha.activa ? Font.Bold : Font.Medium }
        }
        MouseArea {
            id: zona
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: ficha.pulsada()
        }
    }

    // ── Tarjeta central: la ventana de rofi ──
    Rectangle {
        id: tarjeta
        anchors.centerIn: parent
        width: 460 * u
        height: columna.implicitHeight + 28 * u
        radius: 16 * u
        color: Qt.rgba(0.114, 0.125, 0.129, 0.95)
        border { width: 2 * u; color: raiz.carmesi }

        Column {
            id: columna
            anchors { fill: parent; margins: 14 * u }
            spacing: 12 * u

            // Usuarios del equipo, como en GNOME: se elige con un clic o con las flechas.
            // Si hay muchos, la fila se desplaza
            Flickable {
                id: fila
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(parent.width, fichasFila.width)
                height: fichasFila.height
                contentWidth: fichasFila.width
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                function mostrar(x, ancho) {
                    if (x < contentX) contentX = x
                    else if (x + ancho > contentX + width) contentX = x + ancho - width
                }

                Row {
                    id: fichasFila
                    spacing: 4 * u
                    Repeater {
                        id: fichas
                        model: userModel
                        delegate: Ficha {
                            titulo: (model.realName && model.realName !== "") ? model.realName : model.name
                            letra: titulo.charAt(0).toUpperCase()
                            foto: model.icon ? model.icon.toString() : ""
                            activa: index === raiz.elegido
                            onActivaChanged: if (activa) { raiz.nombreElegido = model.name; fila.mostrar(x, width) }
                            Component.onCompleted: if (activa) raiz.nombreElegido = model.name
                            onPulsada: {
                                raiz.manual = false
                                raiz.elegido = index
                                raiz.fallo = false
                                raiz.aviso = ""
                                clave.entrada.forceActiveFocus()
                            }
                        }
                    }
                    Ficha {
                        id: fichaOtro
                        titulo: "Otro…"
                        letra: "…"
                        activa: raiz.manual
                        onActivaChanged: if (activa) fila.mostrar(x, width)
                        onPulsada: {
                            raiz.elegido = -1
                            raiz.manual = true
                            usuario.entrada.forceActiveFocus()
                        }
                    }
                }
            }

            // Solo con «Otro…»: escribir el nombre de una cuenta que no sale en la lista
            Campo {
                id: usuario
                visible: raiz.manual
                icono: "󰀄"
                sugerencia: "Usuario"
                siguiente: clave.entrada
                onAnterior: raiz.cambiarUsuario(-1)
                onPosterior: raiz.cambiarUsuario(1)
            }
            Campo {
                id: clave
                icono: "󰌾"
                sugerencia: "Contraseña…  ♪"
                oculto: true
                siguiente: raiz.manual ? usuario.entrada : clave.entrada
                onAnterior: raiz.cambiarUsuario(-1)
                onPosterior: raiz.cambiarUsuario(1)
            }

            // Mensaje: instrucciones, Bloq Mayús o error
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: raiz.aviso !== "" ? raiz.aviso
                    : keyboard.capsLock ? "Bloq Mayús activado"
                    : fichas.count > 1 ? "Enter para entrar · ← → cambia de usuario"
                    : "Enter para entrar"
                color: (raiz.fallo || (raiz.aviso === "" && keyboard.capsLock)) ? raiz.amarillo : raiz.atenuado
                font { family: raiz.fuente; pixelSize: 12 * u; weight: Font.Medium }
            }

            // Botón principal
            Rectangle {
                width: parent.width
                height: 42 * u
                radius: 12 * u
                gradient: Degradado {}
                opacity: boton.pressed ? 0.8 : 1
                Text {
                    anchors.centerIn: parent
                    text: "Entrar"
                    color: raiz.bg
                    font { family: raiz.fuente; pixelSize: 15 * u; weight: Font.Black }
                }
                MouseArea {
                    id: boton
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: raiz.entrar()
                }
            }

            // Sesiones: como el selector de modo de rofi (la elegida, en vino)
            Row {
                id: sesiones
                width: parent.width
                spacing: 8 * u
                visible: sessionModel.rowCount() > 1
                Repeater {
                    id: listaSesiones
                    model: sessionModel
                    delegate: Rectangle {
                        width: (sesiones.width - sesiones.spacing * (listaSesiones.count - 1)) / Math.max(1, listaSesiones.count)
                        height: 30 * u
                        radius: 9 * u
                        color: index === raiz.sesion ? raiz.vino : raiz.bg2
                        Text {
                            anchors { fill: parent; leftMargin: 6 * u; rightMargin: 6 * u }
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                            text: model.name
                            color: index === raiz.sesion ? raiz.brillante : raiz.atenuado
                            font { family: raiz.fuente; pixelSize: 12 * u; weight: Font.Medium }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: raiz.sesion = index
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        // Empieza en el último usuario que entró; sin lista (o vacía), a escribirlo a mano
        if (fichas.count > 0) {
            raiz.elegido = (userModel.lastIndex >= 0 && userModel.lastIndex < fichas.count) ? userModel.lastIndex : 0
            clave.entrada.forceActiveFocus()
        } else {
            raiz.manual = true
            usuario.entrada.forceActiveFocus()
        }
    }
}
