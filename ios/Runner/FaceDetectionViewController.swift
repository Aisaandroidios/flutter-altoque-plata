import UIKit
import ARKit
import SceneKit

class FaceDetectionViewController: UIViewController {

    // MARK: - IBOutlets
    @IBOutlet weak var sceneView: ARSCNView!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var startButton: UIButton!

    // MARK: - Properties
    private var faceNode: SCNNode?
    private var isDetecting = false
    private var detectionStartTime: Date?
    private var eyeBlinkCount = 0
    private var smileDetected = false
    private var headShakeDetected = false
    private var headNodDetected = false

    // 从Flutter传入的动作数组
    var requiredActions: [String] = ["blink", "smile", "headShake", "headNod"]
    // 完成回调
    var completionHandler: (([String]) -> Void)?

    // 存储捕获的图片路径
    private var capturedImages = [String]()

    // MARK: - 动作检测状态管理
    private var currentActionIndex = 0 // 当前正在检测的动作索引

    // 头部姿态检测
    private var headPitchSamples = [Float]()  // 存储pitch样本(上下点头)
    private var headYawSamples = [Float]()    // 存储yaw样本(左右摇头)
    private let sampleWindowSize = 20         // 样本窗口大小(约0.5秒数据)
    private var isNodding = false             // 是否正在点头
    private var isShaking = false             // 是否正在摇头
    private var lastHeadPitch: Float = 0      // 上一次pitch值
    private var lastHeadYaw: Float = 0        // 上一次yaw值

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupStatusBarBackground()
        setupToolbar()
        setupSceneView()
        setupUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        resetTracking()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        sceneView.session.pause()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        makeSceneViewCircular()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if isBeingDismissed {  // ← 判断是否主动关闭
            completionHandler?([])  // 返回空数组表示取消
        }
    }

//    private func makeSceneViewCircular() {
//        // 确保使用主线程更新UI
//        DispatchQueue.main.async {
//            // 1. 设置圆角
//            let radius = min(self.sceneView.frame.width, self.sceneView.frame.height) / 2
//            self.sceneView.layer.cornerRadius = radius
//            self.sceneView.layer.masksToBounds = true
//
//            // 2. 设置contentMode
//            self.sceneView.contentMode = .scaleAspectFill
//
//            // 3. 添加边框（可选，用于调试）
//            self.sceneView.layer.borderWidth = 2
//            self.sceneView.layer.borderColor = UIColor.systemBlue.cgColor
//
//            // 4. 强制重新布局
//            self.sceneView.setNeedsLayout()
//            self.sceneView.layoutIfNeeded()
//        }
//    }
    private func makeSceneViewCircular() {
            DispatchQueue.main.async {
                let sideLength = min(self.view.frame.width, self.view.frame.height) * 0.8
                let x = (self.view.frame.width - sideLength) / 2
                let y = (self.view.frame.height - sideLength) / 2
                self.sceneView.frame = CGRect(x: x, y: y, width: sideLength, height: sideLength)

                self.sceneView.layer.cornerRadius = sideLength / 2
                self.sceneView.layer.masksToBounds = true

                self.sceneView.contentMode = .scaleAspectFit

                self.sceneView.layer.borderWidth = 2
                self.sceneView.layer.borderColor = UIColor.systemBlue.cgColor

                self.sceneView.setNeedsLayout()
                self.sceneView.layoutIfNeeded()
                print("sceneView frame: \(self.sceneView.frame)")
            }
        }

    // MARK: - Setup
    private func setupSceneView() {
        sceneView.delegate = self
        sceneView.automaticallyUpdatesLighting = true
        sceneView.showsStatistics = false
    }

//    private func setupUI() {
//        statusLabel.text = "Please fit your entire face into the frame."
//        // 移除背景色（设为透明）
//        statusLabel.backgroundColor = .clear
//        // 设置字体颜色为黑色
//        statusLabel.textColor = .blue
//        // 移除圆角相关设置（因为不再需要背景）
//        statusLabel.numberOfLines = 0  // 设置为0表示不限行数
//        statusLabel.layer.cornerRadius = 0
//        statusLabel.clipsToBounds = false
//
//        // 按钮样式保持不变
//        startButton.setTitle("Start detection", for: .normal)
//        startButton.backgroundColor = .systemBlue
//        startButton.setTitleColor(.white, for: .normal)
//        startButton.layer.cornerRadius = 8
//    }

    private func setupUI() {
        statusLabel.text = "Please fit your entire face into the frame."
        statusLabel.backgroundColor = .clear
        statusLabel.textColor = .blue
        statusLabel.numberOfLines = 0
        statusLabel.textAlignment = .center
        statusLabel.lineBreakMode = .byWordWrapping
        statusLabel.adjustsFontSizeToFitWidth = true
        statusLabel.minimumScaleFactor = 0.5
        statusLabel.layer.cornerRadius = 0
        statusLabel.clipsToBounds = false


        startButton.setTitle("Start detection", for: .normal)
        startButton.backgroundColor = .systemBlue
        startButton.setTitleColor(.white, for: .normal)
        startButton.layer.cornerRadius = 8
    }

    private func setupToolbar() {
        let toolbar = UIToolbar()
        toolbar.barTintColor = .systemBlue
        toolbar.isTranslucent = false // 关键：关闭半透明
        toolbar.tintColor = .white

        // 移除顶部边框线
        toolbar.setShadowImage(UIImage(), forToolbarPosition: .any)

        // 返回按钮
        let backButton: UIBarButtonItem
        if #available(iOS 13.0, *) {
            backButton = UIBarButtonItem(
                image: UIImage(systemName: "chevron.left"),
                style: .plain,
                target: self,
                action: #selector(backButtonTapped)
            )
        } else {
            // iOS 12 及以下版本使用自定义图片或文字
            backButton = UIBarButtonItem(
                title: "Return",
                style: .plain,
                target: self,
                action: #selector(backButtonTapped)
            )
        }

        // 标题Label（正确写法）
        let titleLabel = UILabel()
        titleLabel.text = "Facial verification"
        titleLabel.textColor = .white
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.textAlignment = .center

        // 关键修改：使用固定空间的占位符代替flexibleSpace
        let fixedSpace = UIBarButtonItem(barButtonSystemItem: .fixedSpace, target: nil, action: nil)
        fixedSpace.width = 16 // 设置标题与返回按钮的间距

        toolbar.items = [backButton, fixedSpace, UIBarButtonItem(customView: titleLabel)]

        // 约束设置
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(toolbar)

        NSLayoutConstraint.activate([
            toolbar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            toolbar.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    @objc private func backButtonTapped() {
        // 返回逻辑（例如关闭当前页面）
//        navigationController?.popViewController(animated: true)
        print("Back button tapped")
               dismiss(animated: true) {
                   self.completionHandler?([])
               }
    }

    private func setupStatusBarBackground() {
        let statusBarView = UIView()
        statusBarView.backgroundColor = .systemBlue

        // 添加到视图（位于最顶层）
        view.addSubview(statusBarView)
        statusBarView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            statusBarView.topAnchor.constraint(equalTo: view.topAnchor),
            statusBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            statusBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            statusBarView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor)
        ])
    }

    // MARK: - AR Session Management
    private func resetTracking() {
        guard ARFaceTrackingConfiguration.isSupported else {
            statusLabel.text = "This device does not support face tracking."
            return
        }

        let configuration = ARFaceTrackingConfiguration()
        configuration.isLightEstimationEnabled = true

        sceneView.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
    }

//    // MARK: - 图片捕获方法（只在检测到人脸时调用）
//    private func captureFaceImage() {
//        // 确保已捕获图片少于3张且有人脸存在
//        guard capturedImages.count < 3,
//              let currentFrame = sceneView.session.currentFrame,
//              !currentFrame.anchors.isEmpty else {
//            return
//        }
//
//        // 检查是否存在人脸锚点
//        let hasFace = currentFrame.anchors.contains { $0 is ARFaceAnchor }
//        guard hasFace else { return }
//
//        let image = sceneView.snapshot()
//
//        // 保存图片到临时目录
//        let fileName = "face_\(capturedImages.count + 1).jpg"
//        let filePath = NSTemporaryDirectory() + fileName
//
//        if let data = image.jpegData(compressionQuality: 0.8) {
//            do {
//                try data.write(to: URL(fileURLWithPath: filePath))
//                capturedImages.append(filePath)
//                print("成功捕获人脸图片: \(filePath)")
//            } catch {
//                print("保存图片失败: \(error)")
//            }
//        }
//    }
    
    // MARK: - 图片捕获方法（只在检测到完整正脸时调用）
       private func captureFaceImage() {
           // 确保已捕获图片少于3张且有人脸存在
           guard capturedImages.count < 3,
                 let currentFrame = sceneView.session.currentFrame,
                 let faceAnchor = currentFrame.anchors.first(where: { $0 is ARFaceAnchor }) as? ARFaceAnchor else {
               return
           }

        

           // 检查面部特征点是否完整可见（例如两只眼睛和嘴巴）
           let hasCompleteFacialFeatures = detectFaceOcclusion(faceAnchor: faceAnchor)
           guard !hasCompleteFacialFeatures else {
               print("面部特征不完整，跳过捕获")
               return
           }

           let image = sceneView.snapshot()

           // 保存图片到临时目录
           let fileName = "face_\(capturedImages.count + 1).jpg"
           let filePath = NSTemporaryDirectory() + fileName


           if let data = image.jpegData(compressionQuality: 0.8) {
               do {
                   try data.write(to: URL(fileURLWithPath: filePath))
                   capturedImages.append(filePath)
                   print("成功捕获人脸图片: \(filePath)")
               } catch {
                   print("保存图片失败: \(error)")
               }
           }
       }

    
    func detectFaceOcclusion(faceAnchor: ARFaceAnchor) -> Bool {
        let blendShapes = faceAnchor.blendShapes

        // 定义遮挡判断阈值
        let eyeOcclusionThreshold: Float = 0.9
        let mouthOcclusionThreshold: Float = 0.7
        let jawOcclusionThreshold: Float = 0.1
        let cheekOcclusionThreshold: Float = 0.8

        // 提取关键参数（使用可选绑定）
        guard let leftEyeBlink = blendShapes[.eyeBlinkLeft]?.floatValue,
              let rightEyeBlink = blendShapes[.eyeBlinkRight]?.floatValue,
              let mouthClose = blendShapes[.mouthClose]?.floatValue,
              let jawOpen = blendShapes[.jawOpen]?.floatValue else {
            print("⚠️ 无法获取必要的 blendShapes 参数")
            return false
        }

        // 检查眼睛遮挡（双眼同时高值）
        if leftEyeBlink > eyeOcclusionThreshold && rightEyeBlink > eyeOcclusionThreshold {
            return true
        }

        // 检查嘴巴遮挡（嘴巴闭合且下巴不动）
        if mouthClose > mouthOcclusionThreshold && jawOpen < jawOcclusionThreshold {
            return true
        }

        // 检查脸颊遮挡（可选）
        if let cheekSquintLeft = blendShapes[.cheekSquintLeft]?.floatValue,
           let cheekSquintRight = blendShapes[.cheekSquintRight]?.floatValue,
           (cheekSquintLeft > cheekOcclusionThreshold || cheekSquintRight > cheekOcclusionThreshold) {
            return true
        }

        // 如果没有检测到遮挡，打印当前参数值（便于调试）
        print("""
        ✅ 未检测到遮挡，当前参数值：
        - 左眼眨眼: \(leftEyeBlink)
        - 右眼眨眼: \(rightEyeBlink)
        - 嘴巴闭合: \(mouthClose)
        - 下巴张开: \(jawOpen)
        - 左脸颊挤压: \(blendShapes[.cheekSquintLeft]?.floatValue ?? 0)
        - 右脸颊挤压: \(blendShapes[.cheekSquintRight]?.floatValue ?? 0)
        """)

        return false
    }

    // MARK: - Actions
    @IBAction func startDetectionTapped(_ sender: UIButton) {
            isDetecting = !isDetecting
            if isDetecting {
                detectionStartTime = Date()
                eyeBlinkCount = 0
                smileDetected = false
                headShakeDetected = false
                headNodDetected = false
                // 重置头部姿态检测
                headPitchSamples.removeAll()
                headYawSamples.removeAll()
                isNodding = false
                isShaking = false
                lastHeadPitch = 0
                lastHeadYaw = 0
                capturedImages.removeAll()

                startButton.setTitle("Stop detection", for: .normal)
                  updateStatusLabelBasedOnRequiredActions()
              } else {
                  startButton.setTitle("Start detection", for: .normal)
                  statusLabel.text = "Detection has stopped"
              }
    }

    func closeWithResult() {
        completionHandler?(capturedImages)
        dismiss(animated: true)
    }

    private func updateStatusLabelBasedOnRequiredActions() {
        // 如果所有动作都已完成
        if currentActionIndex >= requiredActions.count {
            DispatchQueue.main.async {
                self.statusLabel.text = "Detection Successful!"
            }
            // 回调Flutter
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.closeWithResult()
            }
            return
        }

        // 获取当前需要检测的动作
        let currentAction = requiredActions[currentActionIndex]

        // 根据当前动作显示提示
        var instruction = ""
//        switch currentAction {
//        case "blink":
//            instruction = "请眨眼"
//        case "smile":
//            instruction = "请微笑"
//        case "headShake":
//            instruction = "请左右摇头"
//        case "headNod":
//            instruction = "请上下点头"
//        default:
//            instruction = "请按照提示完成动作"
//        }
//         switch currentAction {
//             case "blink":
//                 instruction = "Por favor, parpadea"
//             case "smile":
//                 instruction = "Por favor, sonríe"
//             case "headShake":
//                 instruction = "Por favor, mueve la cabeza de lado a lado"
//             case "headNod":
//                 instruction = "Por favor, mueve la cabeza hacia arriba y hacia abajo"
//             default:
//                 instruction = "Por favor, sigue las instrucciones"
//         }
        switch currentAction {
            case "blink":
                instruction = "Please blink"
            case "smile":
                instruction = "Please smile"
            case "headShake":
                instruction = "Please shake your head side to side"
            case "headNod":
                instruction = "Please nod your head up and down"
            default:
                instruction = "Please follow the instructions"
        }
        DispatchQueue.main.async {
            self.statusLabel.text = instruction
        }
    }

    // MARK: - 修改后的活体检测方法
    private func checkLiveness(using faceAnchor: ARFaceAnchor) {
        guard isDetecting else { return }

        // 随机捕获图片
//        if currentActionIndex > 0 {
//            captureFaceImage()
//        }
        captureFaceImage()
        // 如果所有动作都已完成，直接返回
        if currentActionIndex >= requiredActions.count {
            return
        }

        let blendShapes = faceAnchor.blendShapes
        let currentAction = requiredActions[currentActionIndex]

        switch currentAction {
        case "blink":
            checkEyeBlink(blendShapes: blendShapes)
        case "smile":
            checkSmile(blendShapes: blendShapes)
        case "headShake":
            checkHeadShake(faceAnchor: faceAnchor)
        case "headNod":
            checkHeadNod(faceAnchor: faceAnchor)
        default:
            break
        }

        // 检查当前动作是否完成
        checkCurrentActionCompletion()
    }

    // 检查当前动作是否完成
    private func checkCurrentActionCompletion() {
        guard currentActionIndex < requiredActions.count else { return }

        let currentAction = requiredActions[currentActionIndex]
        var isCompleted = false

        switch currentAction {
        case "blink":
            isCompleted = eyeBlinkCount >= 1
        case "smile":
            isCompleted = smileDetected
        case "headShake":
            isCompleted = headShakeDetected
        case "headNod":
            isCompleted = headNodDetected
        default:
            break
        }

        if isCompleted {
            // 当前动作完成，准备下一个动作
            moveToNextAction()
        }
    }

    // 移动到下一个检测动作
    private func moveToNextAction() {
        currentActionIndex += 1

        // 重置下一个动作的检测状态
        if currentActionIndex < requiredActions.count {
            let nextAction = requiredActions[currentActionIndex]

            switch nextAction {
            case "blink":
                eyeBlinkCount = 0
            case "smile":
                smileDetected = false
            case "headShake":
                headShakeDetected = false
                headYawSamples.removeAll()
                isShaking = false
            case "headNod":
                headNodDetected = false
                headPitchSamples.removeAll()
                isNodding = false
            default:
                break
            }
        }

        // 更新提示
        updateStatusLabelBasedOnRequiredActions()

        // 检查是否所有动作都已完成
        if currentActionIndex >= requiredActions.count {
            checkAllActionsCompleted()
        }
    }

    private func checkEyeBlink(blendShapes: [ARFaceAnchor.BlendShapeLocation: NSNumber]) {
        let blinkThreshold: Float = 0.5

        if let leftEyeBlink = blendShapes[.eyeBlinkLeft] as? Float,
           leftEyeBlink > blinkThreshold,
           let rightEyeBlink = blendShapes[.eyeBlinkRight] as? Float,
           rightEyeBlink > blinkThreshold {

            eyeBlinkCount += 1
            DispatchQueue.main.async {
                self.statusLabel.text = "Blink detected (\(self.eyeBlinkCount)times)"
                self.updateStatusLabelBasedOnRequiredActions()
            }
        }
    }

    private func checkSmile(blendShapes: [ARFaceAnchor.BlendShapeLocation: NSNumber]) {
        let smileThreshold: Float = 0.3

        if let smile = blendShapes[.mouthSmileLeft] as? Float,
           smile > smileThreshold {
            smileDetected = true
            DispatchQueue.main.async {
                self.statusLabel.text = "Sonrisa detectada"
                self.updateStatusLabelBasedOnRequiredActions()
            }
        }
    }

    private func checkHeadShake(faceAnchor: ARFaceAnchor) {
        // 获取当前头部yaw角度(左右摇头)
        let currentYaw = faceAnchor.transform.eulerAngles.y

        // 保存样本数据
        headYawSamples.append(currentYaw)
        if headYawSamples.count > sampleWindowSize {
            headYawSamples.removeFirst()
        }

        // 需要足够的样本才能开始检测
        guard headYawSamples.count >= 10 else { return }

        // 计算角度变化幅度
        let maxYaw = headYawSamples.max() ?? 0
        let minYaw = headYawSamples.min() ?? 0
        let yawRange = abs(maxYaw - minYaw)

        // 检测阈值，弧度
        let shakeThreshold: Float = 0.3

        // 调试输出
        print("摇头幅度: \(yawRange), 当前yaw: \(currentYaw)")

        if yawRange > shakeThreshold {
            if !isShaking {
                isShaking = true
                headShakeDetected = true
                DispatchQueue.main.async {
                    self.statusLabel.text = "Successful head motion detection"
                    self.updateStatusLabelBasedOnRequiredActions()
                }
            }
        } else {
            isShaking = false
        }

        lastHeadYaw = currentYaw
    }

    private func checkHeadNod(faceAnchor: ARFaceAnchor) {
        // 获取当前头部pitch角度(上下点头)
        let currentPitch = faceAnchor.transform.eulerAngles.x

        // 保存样本数据
        headPitchSamples.append(currentPitch)
        if headPitchSamples.count > sampleWindowSize {
            headPitchSamples.removeFirst()
        }

        // 需要足够的样本才能开始检测
        guard headPitchSamples.count >= 10 else { return }

        // 计算角度变化幅度
        let maxPitch = headPitchSamples.max() ?? 0
        let minPitch = headPitchSamples.min() ?? 0
        let pitchRange = abs(maxPitch - minPitch)

        // 检测阈值，弧度
        let nodThreshold: Float = 0.2

        // 调试输出
        print("点头幅度: \(pitchRange), 当前pitch: \(currentPitch)")

        if pitchRange > nodThreshold {
            if !isNodding {
                isNodding = true
                headNodDetected = true
                DispatchQueue.main.async {
                    self.statusLabel.text = "Pitch detection successful"
                    self.updateStatusLabelBasedOnRequiredActions()
                }
            }
        } else {
            isNodding = false
        }

        lastHeadPitch = currentPitch
    }

    private func checkAllActionsCompleted() {
        var allCompleted = true

        if requiredActions.contains("blink") && eyeBlinkCount < 1 {
            allCompleted = false
        }

        if requiredActions.contains("smile") && !smileDetected {
            allCompleted = false
        }

        if requiredActions.contains("headShake") && !headShakeDetected {
            allCompleted = false
        }

        if requiredActions.contains("headNod") && !headNodDetected {
            allCompleted = false
        }

        if allCompleted {
            DispatchQueue.main.async {
                self.statusLabel.text = "Life verification successful!"
                self.isDetecting = false
                self.startButton.setTitle("Startup detection", for: .normal)
            }
        }
    }
}

extension FaceDetectionViewController: ARSCNViewDelegate {
    func renderer(_ renderer: SCNSceneRenderer, nodeFor anchor: ARAnchor) -> SCNNode? {
        guard let device = sceneView.device else { return nil }

        let faceGeometry = ARSCNFaceGeometry(device: device)
        let faceNode = SCNNode(geometry: faceGeometry)

        // 移除网格显示（注释掉或删除以下两行）
        // faceNode.geometry?.firstMaterial?.fillMode = .lines
        // faceNode.geometry?.firstMaterial?.diffuse.contents = UIColor.white

        // 设置为透明材质
        faceNode.geometry?.firstMaterial?.isDoubleSided = true
        faceNode.geometry?.firstMaterial?.diffuse.contents = UIColor.clear

        self.faceNode = faceNode
        return faceNode
    }

    func renderer(_ renderer: SCNSceneRenderer, didUpdate node: SCNNode, for anchor: ARAnchor) {
        guard let faceAnchor = anchor as? ARFaceAnchor,
              let faceGeometry = node.geometry as? ARSCNFaceGeometry else {
            return
        }

        faceGeometry.update(from: faceAnchor.geometry)
        checkLiveness(using: faceAnchor)
    }
}

extension float4x4 {
    var eulerAngles: SIMD3<Float> {
        // 提取旋转矩阵部分
        let m11 = self.columns.0.x
        let m12 = self.columns.0.y
        let m13 = self.columns.0.z
        let m21 = self.columns.1.x
        let m22 = self.columns.1.y
        let m23 = self.columns.1.z
        let m31 = self.columns.2.x
        let m32 = self.columns.2.y
        let m33 = self.columns.2.z

        // 计算pitch (上下点头)
        let pitch = atan2(-m23, sqrt(m21 * m21 + m22 * m22))

        // 计算yaw (左右摇头)
        let yaw = atan2(m13, m33)

        // 计算roll (头部倾斜)
        let roll = atan2(m12, m11)

        return SIMD3<Float>(pitch, yaw, roll)
    }
}
