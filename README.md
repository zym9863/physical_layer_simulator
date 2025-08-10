[English](README-EN.md) | [简体中文](README.md)

# 网络基石：物理层模拟器 (Physical Layer Simulator)

一个用于入门教学与演示的交互式网络物理层/二层模拟器。你可以从设备库拖拽设备到画布、为设备之间连线、在两台 PC 之间发送数据，实时观察数据包在链路上跳转与高亮效果，帮助理解物理层与基础二层概念。

## 功能特性
- 设备库与拖拽放置
  - 提供 PC、集线器 (Hub)、交换机 (Switch)、中继器 (Repeater)、调制解调器 (Modem)、路由器 (Router)
  - 支持搜索过滤，快速定位设备
- 连接与移动
  - 选择设备后，点击右下角“连接设备”进入连接模式，再点击目标设备即可连线
  - 自动选择首个空闲端口，达到端口上限将无法继续连线
  - 支持在画布上自由拖动设备位置
- 可视化与动画
  - 线缆实时绘制，并显示简写标签（ETH/UTP/STP/FIBER/COAX）
  - 发送数据时，相关设备和线缆会高亮，展示逐跳传输
- 数据包模拟
  - 通过“发送数据”在两台 PC 之间发起数据传输
  - 简化的广播/邻接转发逻辑：优先直连，否则走第一条可用连线
- 网络统计与管理
  - 一键清空网络拓扑
  - 查看设备总数、连线总数、设备类型分布、活动数据包数量
- 多标签页
  - 网络拓扑：搭建与模拟主工作区
  - 知识库：基础概念与设备说明
  - 挑战：按难度提供练习任务与提示

## 快速开始
- 先决条件
  - Dart SDK >= 3.8.1（推荐使用最新版稳定 Flutter SDK）
- 安装依赖
  - `flutter pub get`
- 运行项目（任选其一）
  - `flutter run -d chrome`
  - `flutter run -d macos` / `windows` / `linux`
  - `flutter run -d android` / `ios`
- 构建产物（示例）
  - Web：`flutter build web`
  - Android：`flutter build apk`
  - iOS/macOS/Windows/Linux：按平台使用对应的 `flutter build <platform>`

## 使用指南
1. 打开应用默认进入“网络拓扑”标签页。
2. 在左侧设备库搜索或直接拖拽设备到画布。
3. 选择一个设备，点击右下角“连接设备”，再点击目标设备完成连线。
4. 在画布上拖动设备可调整其位置；点击可选择，高亮显示；长按可打开“属性/删除”菜单。
5. 点击右下角“发送数据”，在弹窗里选择源 PC、目标 PC 与数据内容，开始可视化传输。
6. 顶部应用栏操作：
   - 显示/隐藏设备库面板
   - 清空网络（不可撤销）
   - 查看网络统计信息
7. 切换到“知识库”和“挑战”标签学习相关概念与完成练习。

## 设备与连线规则（默认）
- 设备与端口（最大连接数）
  - PC：1 口
  - 集线器 Hub：4 口（半双工，共享冲突域）
  - 交换机 Switch：8 口（全双工，每端口独立冲突域）
  - 中继器 Repeater：2 口（信号放大/再生）
  - 调制解调器 Modem：2 口（数字/模拟转换）
  - 路由器 Router：4 口（跨网段转发）
- 连线
  - 默认使用以太网线（ETH），线缆与设备在传输时会高亮
  - 系统会自动分配首个空闲端口；当设备端口占满时无法继续连线

## 数据包模拟逻辑（简化）
- 仅在 PC 与 PC 之间发起
- 每 500ms 更新一次位置，按以下策略逐跳：
  - 若有直连，直接送达
  - 否则选择第一条可用连线向邻接设备转发（近似广播/泛洪示意）
- 到达目标或无路可达即结束；过程中的设备与线缆会有动画与高亮效果

## 目录结构（核心）
- `lib/main.dart` 应用入口，主题与路由
- `lib/controllers/network_topology_controller.dart` 拓扑状态、连线、数据包模拟、统计
- `lib/models/` 设备、挑战等数据模型
  - `device_library.dart` 设备库定义与设备说明
  - `network_device.dart` 设备、线缆、数据包等实体
  - `challenge.dart` 挑战列表与难度
- `lib/views/` 页面
  - `main_screen.dart` 顶部标签、操作与整体布局
  - `network_canvas.dart` 画布与拖拽、连接、发送数据的 UI
  - `device_library_panel.dart` 左侧设备库与搜索
  - `knowledge_base_screen.dart` 知识库
  - `challenges_screen.dart` 挑战任务
- `lib/widgets/` 组件
  - `device_widget.dart` 设备节点的交互与状态动画
  - `cable_painter.dart` 线缆绘制与传输效果
  - `data_packet_widget.dart` 数据包动画

## 依赖与技术栈（节选）
- Flutter (Material 3)
- provider：状态管理
- font_awesome_flutter：图标

## 注意事项
- 本项目用于教学演示，未实现真实网络协议细节（如完整的 MAC 学习/转发表、冲突检测、路由算法等）
- 你可以在此基础上扩展更精细的协议行为、性能统计与可视化

## 贡献
欢迎通过 Issue/PR 参与改进：
- 修复 bug 或改进交互体验
- 完善知识库内容与挑战题库
- 增强数据包转发逻辑，支持 MAC 学习、路由选择等

如需讨论新特性或遇到问题，欢迎先发起 Issue。
