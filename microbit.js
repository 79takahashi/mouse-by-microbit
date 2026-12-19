let p1IsHolding = false
let lastTime = 0
let isHolding = false
let now = 0
let newlineIndex = 0
let incoming = ""
let rxBuffer = ""
serial.redirectToUSB()
basic.forever(function () {
    incoming = serial.readString()
    if (incoming.length > 0) {
        rxBuffer = "" + rxBuffer + incoming
        newlineIndex = rxBuffer.indexOf("\n")
        while (newlineIndex >= 0) {
            let cmd = rxBuffer.substr(0, newlineIndex).trim()
            rxBuffer = rxBuffer.substr(newlineIndex + 1)
            if (cmd == "NData") {
                serial.writeLine("Temp" + input.temperature())
            }
            newlineIndex = rxBuffer.indexOf("\n")
        }
    }
    now = control.millis()
    if (input.buttonIsPressed(Button.A)) {
        if (!(isHolding)) {
            serial.writeLine("DOWN")
            isHolding = true
            lastTime = now + 200
        } else if (now >= lastTime) {
            serial.writeLine("DOWN")
            lastTime = now + 50
        }
    } else if (input.buttonIsPressed(Button.B)) {
        if (!(isHolding)) {
            serial.writeLine("UP")
            isHolding = true
            lastTime = now + 200
        } else if (now >= lastTime) {
            serial.writeLine("UP")
            lastTime = now + 50
        }
    } else {
        isHolding = false
    }
    if (input.pinIsPressed(TouchPin.P1)) {
        if (!(p1IsHolding)) {
            serial.writeLine("p1")
            p1IsHolding = true
        }
    } else {
        if (p1IsHolding) {
            p1IsHolding = false
        }
    }
})
