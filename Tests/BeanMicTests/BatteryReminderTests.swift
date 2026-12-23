// SPDX-License-Identifier: Apache-2.0
import Testing
@testable import BeanMic

@Test func alertStrictlyBelowTwentyOnEveryFreshReading() {
    for percent in [0, 10, 19, 20, 21, 100, 101, -1] {
        var state = BatteryReading()
        let expected = (0..<20).contains(percent) ? percent : nil
        for _ in 0..<3 {
            let alert = state.update(recorder: percent, chargingCase: percent)
            #expect(alert == BatteryWarning(recorder: expected, chargingCase: expected))
        }
    }
}

@Test func ignoreOnlyTheComponentThatIsCharging() {
    for mic in [false, true] {
        for box in [false, true] {
            var state = BatteryReading()
            let alert = state.update(recorder: 10, chargingCase: 16, recorderCharging: mic, caseCharging: box)
            #expect(alert.recorder == (mic ? nil : 10))
            #expect(alert.chargingCase == (box ? nil : 16))
            #expect(state.low == alert)
            #expect(state.update(recorder: 10, chargingCase: 16) == alert)
        }
    }
}

@Test func unknownAndPartialReadingsDoNotRepeatStaleWarnings() {
    var state = BatteryReading()
    #expect(state.update() == BatteryWarning())
    #expect(state.update(chargingCase: 10) == BatteryWarning(chargingCase: 10))
    #expect(state.update(recorder: 80) == BatteryWarning())
    #expect(state.update(recorder: 19) == BatteryWarning(recorder: 19))
    #expect(state.low.minimum == 10)
    #expect(state.update(chargingCase: 20) == BatteryWarning())
    #expect(state.low.minimum == 19)
    #expect(state.update(recorder: 20) == BatteryWarning())
    #expect(state.low.minimum == nil)
}

@Test func unplugWhileStillLowAlertsOnlyTheNewlyUnpluggedPart() {
    var state = BatteryReading()
    #expect(state.update(recorder: 10, chargingCase: 12, recorderCharging: true, caseCharging: true).minimum == nil)
    #expect(state.update(recorderCharging: false, caseCharging: true) == BatteryWarning(recorder: 10))
    #expect(state.update(recorderCharging: false, caseCharging: true).minimum == nil)
    #expect(state.update(recorderCharging: false, caseCharging: false) == BatteryWarning(chargingCase: 12))
    #expect(state.update(recorderCharging: true, caseCharging: true).minimum == nil)
    #expect(state.update(recorder: 20, chargingCase: 80, recorderCharging: false, caseCharging: false).minimum == nil)
}

@Test func recheckChargingAfterPermissionPrompt() {
    var state = BatteryReading()
    let pending = state.update(recorder: 10, chargingCase: 15)
    _ = state.update(recorderCharging: true)
    #expect(pending.stillLow(in: state) == BatteryWarning(chargingCase: 15))
    _ = state.update(chargingCase: 20)
    #expect(pending.stillLow(in: state).minimum == nil)
    #expect(pending.stillLow(in: BatteryReading()).minimum == nil)
}

@Test func lowBatteryTextNamesEachLowPartInBothLanguages() {
    let both = BatteryWarning(recorder: 10, chargingCase: 19)
    #expect(both.message(.chinese).contains("录音豆剩余 10%"))
    #expect(both.message(.chinese).contains("充电盒剩余 19%"))
    #expect(both.message(.english).contains("Recorder at 10%"))
    #expect(both.message(.english).contains("Charging case at 19%"))
    #expect(BatteryWarning().message(.english).isEmpty)
}
