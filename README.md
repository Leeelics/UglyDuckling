# 🦢 Ugly Duckling - 丑小鸭变天鹅

一个激励性的Flutter应用，通过追踪天鹅臂练习次数，帮助你通过微小的积累实现蜕变。

## 功能特点

- 📱 **跨平台支持**: 同时支持Android和iOS
- 📷 **前置摄像头检测**: 使用Google ML Kit进行实时姿态识别
- 🔢 **自动计数**: 智能识别天鹅臂动作并自动计数
- 📊 **进度追踪**: 记录每日和累计练习次数
- 📅 **历史记录**: 查看最近7天的练习历史
- 💾 **本地存储**: 使用SharedPreferences保存数据

## 技术栈

- **Flutter**: 跨平台UI框架
- **Camera**: 相机访问和图像流处理
- **Google ML Kit**: 姿态检测和识别
- **SharedPreferences**: 本地数据持久化
- **Permission Handler**: 权限管理

## 安装步骤

### 前置要求

1. 安装Flutter SDK (3.0.0或更高版本)
2. 安装Android Studio (用于Android开发)
3. 安装Xcode (用于iOS开发，仅Mac)

### 安装依赖

```bash
cd ugly_duckling
flutter pub get
```

### 运行应用

#### Android
```bash
flutter run
```

#### iOS
```bash
cd ios
pod install
cd ..
flutter run
```

## 使用说明

1. **启动应用**: 打开应用后会看到主屏幕，显示今日和累计完成次数
2. **开始练习**: 点击"开始练习天鹅臂"按钮
3. **授予权限**: 首次使用需要授予相机权限
4. **开始检测**: 点击"开始"按钮，将手机放在合适位置
5. **做天鹅臂**: 将双臂举过肩膀，应用会自动识别并计数
6. **查看进度**: 返回主屏幕查看今日完成次数和历史记录

## 天鹅臂动作说明

天鹅臂是一种简单有效的手臂塑形动作：

1. 站立，双脚与肩同宽
2. 双臂向两侧平举至肩膀高度
3. 保持手臂伸直，向上举过头顶
4. 缓慢放下至肩膀高度
5. 重复动作

应用会检测你的双手腕是否高于肩膀，每完成一次完整动作自动计数。

## 项目结构

```
ugly_duckling/
├── lib/
│   ├── main.dart                    # 应用入口
│   └── screens/
│       ├── home_screen.dart         # 主屏幕（统计和历史）
│       └── exercise_screen.dart     # 练习屏幕（相机和检测）
├── android/                         # Android配置
├── ios/                            # iOS配置
└── pubspec.yaml                    # 依赖配置
```

## 权限配置

### Android (AndroidManifest.xml)
- `CAMERA`: 访问相机
- `INTERNET`: ML Kit模型下载

### iOS (Info.plist)
- `NSCameraUsageDescription`: 相机使用说明

## 故障排除

### 相机无法启动
- 确保已授予相机权限
- 检查设备是否有前置摄像头
- 重启应用

### 姿态检测不准确
- 确保光线充足
- 保持适当距离（1-2米）
- 确保全身在画面中

### Android构建失败
- 确保minSdkVersion >= 21
- 运行 `flutter clean` 后重新构建

### iOS构建失败
- 运行 `cd ios && pod install`
- 确保Xcode版本最新

## 开发计划

- [ ] 添加语音提示
- [ ] 支持更多运动类型
- [ ] 添加成就系统
- [ ] 社交分享功能
- [ ] 数据云同步

## 灵感来源

这个应用的灵感来自"丑小鸭变天鹅"的故事。通过每天坚持做天鹅臂这样简单的动作，积累微小的改变，最终实现身体和心态的蜕变。

每一次举起手臂，都是向更好的自己迈进一步。

## 许可证

MIT License

## 贡献

欢迎提交Issue和Pull Request！
