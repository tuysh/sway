// Arnés para ver el tema de SDDM sin SDDM: simula los objetos que el greeter pone en el
// contexto (sddm, userModel, sessionModel, keyboard, config). Con Qt 6:
//     /usr/lib64/qt6/bin/qml sddm/probar.qml      (o: qml6 sddm/probar.qml)
// «Entrar» siempre responde con contraseña incorrecta, para ver ese estado.
import QtQuick
import QtQuick.Window

Window {
    width: 1920; height: 1080; visible: true
    QtObject {
        id: sddm
        property string hostName: "fedora-teto"
        property bool canSuspend: true
        property bool canReboot: true
        property bool canPowerOff: true
        signal loginSucceeded()
        signal loginFailed()
        signal informationMessage(string message)
        function login(u, p, s) { console.log("login", u, s); loginFailed() }
        function suspend() {} function reboot() {} function powerOff() {}
    }
    // Los mismos campos que da SDDM por usuario; «icon» vacío o genérico = se dibuja la inicial
    ListModel {
        id: userModel
        property int lastIndex: 0
        property string lastUser: "tuysh"
        ListElement { name: "tuysh"; realName: "Tuysh"; homeDir: "/home/tuysh"; icon: "/usr/share/sddm/faces/.face.icon"; needsPassword: true }
        ListElement { name: "teto"; realName: "Kasane Teto"; homeDir: "/home/teto"; icon: "../../capturas/lanzador.png"; needsPassword: true }
        ListElement { name: "invitado"; realName: ""; homeDir: "/home/invitado"; icon: ""; needsPassword: true }
    }
    QtObject { id: keyboard; property bool capsLock: false }
    QtObject { id: config; property string background: "../../fondos/teto-login.png" }
    ListModel {
        id: sessionModel
        property int lastIndex: 0
        ListElement { name: "Sway" }
        ListElement { name: "Sway (depuración)" }
    }
    Loader { anchors.fill: parent; source: "teto/Main.qml"; focus: true }
}
