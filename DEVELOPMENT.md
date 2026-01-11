# 开发规则文档

## 版本管理规则

### 版本号格式

遵循[语义化版本](https://semver.org/lang/zh-CN/)规范，格式为：`主版本号.次版本号.修订号`（如 `1.0.0`）。

- **主版本号**：当你做了不兼容的API更改
- **次版本号**：当你添加了向后兼容的新功能
- **修订号**：当你做了向后兼容的bug修复

### 版本号管理位置

#### 1. pubspec.yaml 文件

这是Flutter项目的主要版本管理文件：

```yaml
name: ugly_duckling
description: A Flutter app for pose detection exercises
version: 1.0.0+1  # 版本号+构建号
```

- `version`: 应用的版本号，格式为 `x.y.z+build`
- `build`: 构建号，用于区分同一版本的不同构建

#### 2. 平台特定文件

- **Android**: `android/app/build.gradle` 中的 `versionCode` 和 `versionName`
- **iOS**: `ios/Runner/Info.plist` 中的 `CFBundleShortVersionString` 和 `CFBundleVersion`

### 版本升级流程

#### 步骤1: 更新 pubspec.yaml

```yaml
# 从 1.0.0+1 升级到 1.1.0+2
version: 1.1.0+2
```

#### 步骤2: 同步平台特定文件

运行以下命令自动同步版本号到各平台：

```bash
flutter pub get
```

#### 步骤3: 验证版本号更新

##### Android 验证
检查 `android/app/build.gradle` 文件：

```gradle
defaultConfig {
    versionCode 2  // 对应构建号
    versionName "1.1.0"  // 对应版本号
}
```

##### iOS 验证
检查 `ios/Runner/Info.plist` 文件：

```xml
<key>CFBundleShortVersionString</key>
<string>1.1.0</string>  <!-- 版本号 -->
<key>CFBundleVersion</key>
<string>2</string>  <!-- 构建号 -->
```

### 版本管理最佳实践

#### 1. 版本控制策略

- **补丁版本**（x.y.z+1）：修复bug，不引入新功能
- **次版本**（x.y+1.0+1）：添加新功能，保持向后兼容
- **主版本**（x+1.0.0+1）：引入不兼容的API更改

#### 2. 版本发布流程

1. **创建版本分支**：从主分支创建 `release/x.y.z` 分支
2. **更新版本号**：修改 `pubspec.yaml` 中的版本号
3. **运行测试**：确保所有测试通过
4. **构建应用**：为各平台构建发布版本
5. **创建版本标签**：在git中创建版本标签 `v1.1.0`
6. **发布应用**：提交到应用商店

#### 3. 自动化版本管理

运行以下命令自动同步版本号：

```bash
flutter pub get
```

### 版本发布清单

在发布新版本前，确保完成以下任务：

- [ ] 更新 `pubspec.yaml` 中的版本号
- [ ] 运行 `flutter pub get` 同步版本号
- [ ] 执行所有测试确保应用正常
- [ ] 更新 `README.md` 和其他文档
- [ ] 生成更新日志（CHANGELOG.md）
- [ ] 创建git标签标记版本
- [ ] 构建并测试发布版本
- [ ] 提交到应用商店

## 开发流程

### 分支管理

- **main**：主分支，用于发布稳定版本
- **develop**：开发分支，集成所有新功能
- **feature/**：功能分支，用于开发新功能
- **bugfix/**：bug修复分支，用于修复问题
- **release/**：发布分支，用于准备新版本

### 提交规范

遵循 [Conventional Commits](https://www.conventionalcommits.org/zh-hans/v1.0.0/) 规范：

```
<类型>[可选的作用域]: <描述>

[可选的正文]

[可选的脚注]
```

类型包括：
- **feat**：新功能
- **fix**：bug修复
- **docs**：文档更新
- **style**：代码风格更改
- **refactor**：代码重构
- **test**：测试更新
- **chore**：构建过程或辅助工具的变动

### 代码质量

- 运行 `flutter analyze` 确保代码质量
- 运行 `flutter test` 确保测试通过
- 遵循项目的代码风格指南

## 构建与部署

### 构建命令

- **开发构建**：`flutter run`
- **Android 构建**：`flutter build appbundle`
- **iOS 构建**：`flutter build ipa`
- **Web 构建**：`flutter build web`

### 部署流程

1. **构建应用**：使用对应平台的构建命令
2. **测试构建**：在设备上测试构建版本
3. **提交到应用商店**：
   - Android: 提交到 Google Play Console
   - iOS: 提交到 App Store Connect
   - Web: 部署到 Web 服务器

## 常见问题

### 版本号同步问题

如果平台特定文件的版本号未自动同步，可手动更新：

- **Android**: 更新 `android/app/build.gradle` 中的 `versionCode` 和 `versionName`
- **iOS**: 更新 `ios/Runner/Info.plist` 中的 `CFBundleShortVersionString` 和 `CFBundleVersion`

### 构建失败问题

- 确保所有依赖已正确安装：`flutter pub get`
- 确保签名配置正确
- 检查平台特定的构建要求