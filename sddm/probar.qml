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
    QtObject { id: userModel; property string lastUser: "tuysh" }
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
