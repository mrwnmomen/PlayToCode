import AudioToolbox
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PracticeSounds") {
      let channel = FlutterMethodChannel(name: "playtocode/systemSounds", binaryMessenger: registrar.messenger())
      var sounds = [String: SystemSoundID]()
      channel.setMethodCallHandler { call, result in
        guard call.method == "play", let cue = call.arguments as? String,
              ["pop", "tap", "correct", "retry", "streak", "complete", "perfect"].contains(cue)
        else { result(FlutterMethodNotImplemented); return }
        if sounds[cue] == nil {
          let key = registrar.lookupKey(forAsset: "assets/sounds/\(cue).wav")
          var sound: SystemSoundID = 0
          guard let url = Bundle.main.url(forResource: key, withExtension: nil),
                AudioServicesCreateSystemSoundID(url as CFURL, &sound) == kAudioServicesNoError
          else { result(FlutterError(code: "audio", message: "Cannot load cue", details: cue)); return }
          sounds[cue] = sound
        }
        if let sound = sounds[cue] { AudioServicesPlaySystemSound(sound) }
        result(nil)
      }
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "GlassNavigation") {
      registrar.register(
        GlassNavigationFactory(messenger: registrar.messenger()),
        withId: "playtocode/glass_navigation"
      )
    }
  }
}

private final class GlassNavigationFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    let selectedIndex = (args as? [String: Any])?["selectedIndex"] as? Int ?? 0
    return GlassNavigationPlatformView(
      frame: frame, id: viewId, messenger: messenger, selectedIndex: selectedIndex
    )
  }
}

private final class GlassNavigationPlatformView: NSObject, FlutterPlatformView {
  private let navigationView: GlassNavigationView
  private let channel: FlutterMethodChannel

  init(frame: CGRect, id: Int64, messenger: FlutterBinaryMessenger, selectedIndex: Int) {
    navigationView = GlassNavigationView(frame: frame, selectedIndex: selectedIndex)
    channel = FlutterMethodChannel(
      name: "playtocode/glass_navigation/\(id)", binaryMessenger: messenger
    )
    super.init()
    navigationView.onSelected = { [weak self] index in
      self?.channel.invokeMethod("selected", arguments: index)
    }
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "select", let index = call.arguments as? Int else {
        result(FlutterMethodNotImplemented)
        return
      }
      self?.navigationView.select(index, animated: true)
      result(nil)
    }
  }

  deinit { channel.setMethodCallHandler(nil) }
  func view() -> UIView { navigationView }
}

private final class GlassNavigationView: UIView {
  var onSelected: ((Int) -> Void)?
  private let material = UIVisualEffectView()
  private let selection = UIView()
  private var buttons: [UIButton] = []
  private var selectedIndex: Int
  private let accent = UIColor(red: 0.40, green: 0.27, blue: 0.71, alpha: 1)

  init(frame: CGRect, selectedIndex: Int) {
    self.selectedIndex = min(max(selectedIndex, 0), 3)
    super.init(frame: frame)
    backgroundColor = .clear
    layer.shadowColor = UIColor.black.cgColor
    layer.shadowOpacity = 0.10
    layer.shadowRadius = 16
    layer.shadowOffset = CGSize(width: 0, height: 6)
    addSubview(material)
    material.clipsToBounds = true
    material.contentView.addSubview(selection)
    selection.backgroundColor = accent.withAlphaComponent(0.11)
    selection.isUserInteractionEnabled = false

    let titles = ["Classic", "Weekly", "Quests", "Profile"]
    let symbols = ["square.stack.3d.up", "calendar", "trophy", "person.crop.circle"]
    for index in titles.indices {
      let button = UIButton(type: .system)
      var configuration = UIButton.Configuration.plain()
      configuration.image = UIImage(systemName: symbols[index])
      configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(
        pointSize: 22, weight: .medium
      )
      configuration.title = titles[index]
      configuration.imagePlacement = .top
      configuration.imagePadding = 4
      configuration.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 2, bottom: 6, trailing: 2)
      configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
        var updated = attributes
        updated.font = UIFont.systemFont(ofSize: 11, weight: .semibold)
        return updated
      }
      button.configuration = configuration
      button.tag = index
      button.accessibilityLabel = titles[index]
      button.addTarget(self, action: #selector(tapped(_:)), for: .touchUpInside)
      buttons.append(button)
      material.contentView.addSubview(button)
    }
    updateMaterial()
    select(self.selectedIndex, animated: false)
    NotificationCenter.default.addObserver(
      self, selector: #selector(updateMaterial),
      name: UIAccessibility.reduceTransparencyStatusDidChangeNotification, object: nil
    )
  }

  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
  deinit { NotificationCenter.default.removeObserver(self) }

  @objc private func updateMaterial() {
    if UIAccessibility.isReduceTransparencyEnabled {
      material.effect = nil
      material.backgroundColor = .secondarySystemBackground
    } else if #available(iOS 26.0, *) {
      let glass = UIGlassEffect(style: .regular)
      glass.isInteractive = true
      material.backgroundColor = .clear
      material.effect = glass
    } else {
      material.backgroundColor = .clear
      material.effect = UIBlurEffect(style: .systemUltraThinMaterial)
    }
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    material.frame = bounds
    material.layer.cornerRadius = bounds.height / 2
    if #available(iOS 26.0, *) {
      material.cornerConfiguration = .capsule()
    }
    let width = max(0, bounds.width - 12) / 4
    for (index, button) in buttons.enumerated() {
      button.frame = CGRect(x: 6 + CGFloat(index) * width, y: 6, width: width, height: max(0, bounds.height - 12))
    }
    selection.frame = buttons[selectedIndex].frame
    selection.layer.cornerRadius = selection.bounds.height / 2
    layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: bounds.height / 2).cgPath
  }

  func select(_ index: Int, animated: Bool) {
    guard buttons.indices.contains(index) else { return }
    selectedIndex = index
    for (buttonIndex, button) in buttons.enumerated() {
      button.configuration?.baseForegroundColor = buttonIndex == index ? accent : .secondaryLabel
      button.accessibilityTraits = buttonIndex == index ? [.button, .selected] : [.button]
    }
    let changes = { self.selection.frame = self.buttons[index].frame }
    if animated && !UIAccessibility.isReduceMotionEnabled {
      UIView.animate(withDuration: 0.26, delay: 0, options: [.curveEaseOut, .beginFromCurrentState], animations: changes)
    } else {
      changes()
    }
  }

  @objc private func tapped(_ sender: UIButton) {
    select(sender.tag, animated: true)
    onSelected?(sender.tag)
  }
}
