import AVFoundation

final class Audio {
  var music: AVAudioPlayer?
  var bank = [SoundFX: [AVAudioPlayer]]()
  init() {
    music = try? AVAudioPlayer(contentsOf: resource("Kitsu.wav"))
    music?.numberOfLoops = -1
    music?.volume = 0.38
    music?.prepareToPlay()
    for fx in SoundFX.allCases {
      let data = effect(fx)
      bank[fx] = (0..<2).compactMap { _ in try? AVAudioPlayer(data: data) }
    }
  }
  func update(_ g: Arena, _ active: Bool) {
    if !g.profile.muted && g.opts.music && active {
      if music?.isPlaying != true { music?.play() }
      music?.volume = g.mode == .battle ? 0.47 : 0.30
    } else if music?.isPlaying == true {
      music?.pause()
    }
  }
  func play(_ fx: SoundFX) {
    guard let player = bank[fx]?.first(where: { !$0.isPlaying }) else { return }
    player.currentTime = 0
    player.volume = 0.3
    player.play()
  }
  func effect(_ fx: SoundFX) -> Data {
    let length: Float = [0.15, 0.1, 0.36, 1, 0.65, 0.25, 0.21, 0.46, 0.1, 0.71, 0.8, 0.19, 0.26, 0.54][fx.rawValue]
    let count = Int(length * 24000)
    var data = Data()
    func word(_ i: Int, _ n: Int = 4) {
      for j in 0..<n { data.append(UInt8(truncatingIfNeeded: i >> (8 * j))) }
    }
    data.append(contentsOf: "RIFF".utf8)
    word(36 + count * 2)
    data.append(contentsOf: "WAVEfmt ".utf8)
    word(16)
    word(1, 2)
    word(1, 2)
    word(24000)
    word(48000)
    word(2, 2)
    word(16, 2)
    data.append(contentsOf: "data".utf8)
    word(count * 2)
    var noise: Float = 0
    var phase: Float = 0
    for i in 0..<count {
      let u = Float(i) / Float(count)
      noise = 0.56 * noise + 0.44 * Float.random(in: -1...1)
      let hz: Float
      let air: Float
      switch fx {
      case .heave:
        hz=220-158*u
        air=0.94
      case .chisel:
        hz=1235+16*exp(-u*57)
        air=0.18+0.8*exp(-u*46)
      case .fracture:
        hz=295-233*sqrt(u)
        air=0.64
      case .shot:
        hz = 520 - 435 * sqrt(u)
        air = 0.43
      case .hit:
        hz = 155 - 83 * u
        air = 0.66
      case .coin:
        hz = u < 0.21 ? 1290 : 1870
        air = 0.016
      case .roll:
        hz = 170 + 1200 * u * u + sin(u * u * 52) * 70
        air = 0.49
      case .reveal:
        hz = 845 + 90 * sqrt(u)
        air = 0.01
      case .hurt:
        hz = 110 - 72 * u
        air = 0.53
      case .dash:
        hz = 700 - 510 * u
        air = 0.89
      case .nova:
        hz = 167 - 138 * sqrt(u)
        air = 0.46
      case .choose:
        hz = 610 + 330 * u
        air = 0.05
      case .clear:
        hz = 680 + 230 * u
        air = 0.04
      case .lose:
        hz = 210 - 160 * sqrt(u)
        air = 0.38
      }
      phase += hz * tau / 24000
      let env = min(1, u * 100) * pow(1 - u, fx == .roll ? 0.4 : 1.8)
      let tone = sin(phase) * 0.53 + sin(phase * 2.01) * 0.19
      var sample = (tone * (1 - air) + noise * air) * env
      let time=Float(i)/24000
      if fx == .heave { sample *= sin(pi*u)*u*2 }
      if fx == .chisel {
        // A short, low contact thump under the pick's metallic ring.
        sample += sin(time*911)*exp(-u*22)*0.49
        sample += (sin(time*14127)+sin(time*22572))*0.15*exp(-u*7)
      }
      if fx == .fracture {
        let bits=max(0,sin(u*98)+sin(u*176+0.7))
        sample+=bits*(noise*0.59+sin(phase*7.4)*0.17)*(1-u)
      }
      word(Int(sample * 17400), 2)
    }
    return data
  }
}
