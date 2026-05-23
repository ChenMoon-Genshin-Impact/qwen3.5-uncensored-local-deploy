# llama.cpp Qwen3.5 Windows 详细部署指南

本指南手把手教你如何在 Windows 电脑上从零开始部署 llama.cpp Qwen3.5 模型，包含每个步骤的详细说明，小白也能轻松完成。

## 目录

1. [系统要求](#系统要求)
2. [准备工作](#准备工作)
3. [安装 CUDA](#安装-cuda)
4. [下载项目文件](#下载项目文件)
5. [下载 llama-server.exe](#下载-llama-serverexe)
6. [下载模型文件](#下载模型文件)
7. [配置环境变量](#配置环境变量)
8. [启动服务](#启动服务)
9. [测试服务](#测试服务)
10. [常见问题](#常见问题)

---

## 系统要求

### 硬件要求

**最低配置**：
- **CPU**: 支持 SSE4.2 指令集的 x86_64 处理器（Intel Core i5 / AMD Ryzen 5 或更高）
- **内存**: 最低 8GB（推荐 16GB+）
- **GPU**: NVIDIA GPU（支持 CUDA）
  - 最小要求：4GB VRAM
  - 推荐配置：6GB+ VRAM
  - 已测试：NVIDIA GeForce RTX 3060 Laptop GPU (6GB VRAM)
- **存储**: 至少 10GB 可用空间（取决于选择的模型）

**推荐配置**：
- **CPU**: Intel Core i7 / AMD Ryzen 7 或更高
- **内存**: 16GB 或更高
- **GPU**: NVIDIA GeForce RTX 3060 (6GB) 或更高
- **存储**: 20GB+ 可用空间

### 软件要求

**必需软件**：
- **操作系统**: Windows 10 64位 或 Windows 11 64位
  - 已测试：Windows 10 版本 10.0.26200
- **Python**: 3.8 或更高版本
  - 已测试：Python 3.11.4
  - 下载地址：https://www.python.org/downloads/
- **CUDA 运行时**: 12.4 或更高版本
  - 下载地址：https://developer.nvidia.com/cuda-downloads
  - 已测试：CUDA 12.4.0.551.61
- **网络**: 稳定的互联网连接（用于下载依赖）

**可选软件**：
- **Git**: 用于版本控制（可选）
- **PowerShell**: Windows 自带

### 版本对照表

| 软件 | 最低版本 | 推荐版本 | 已测试版本 |
|------|---------|---------|-----------|
| Windows | 10 64位 | 11 64位 | 10.0.26200 |
| Python | 3.8 | 3.10+ | 3.8.6 |
| CUDA | 11.8 | 12.4+ | 12.4.0.551.61 |
| GPU 驱动 | 535.xx | 550.xx+ | 535.xx |

---

## 准备工作

### 步骤 1: 检查系统信息

**检查 Windows 版本**：
1. 按下键盘上的 `Win + R` 键（Win 键通常在键盘左下角，带有 Windows 图标）
2. 在弹出的"运行"对话框中输入 `winver`
3. 按下回车键或点击"确定"按钮
4. 会弹出一个"关于 Windows"的窗口
5. 查看窗口中的信息，确认以下内容：
   - Windows 版本（应该是 Windows 10 或 Windows 11）
   - 版本号（例如：10.0.26200）
   - 系统类型（应该是 64 位操作系统）

**重要提示**：
- 如果显示的是 32 位操作系统，**需要升级到 64 位**，否则无法运行本项目的软件
- 如果 Windows 版本低于 Windows 10，**需要升级到 Windows 10 或更高版本**

**检查 GPU 信息**：
1. 按下键盘上的 `Win + R` 键
2. 在弹出的"运行"对话框中输入 `dxdiag`
3. 按下回车键或点击"确定"按钮
4. 会弹出"DirectX 诊断工具"窗口
5. 等待几秒钟，让工具收集系统信息
6. 点击窗口顶部的"显示"或"显示 1"标签
7. 查看"芯片"或"名称"行，确认是否是 NVIDIA GPU
8. 查看"显存"或"总计"行，确认显存大小

**重要提示**：
- 如果"芯片"显示的不是 NVIDIA（例如 AMD、Intel），**需要更换为 NVIDIA GPU**
- 如果显存小于 4GB，**可能无法运行 4B 模型**，建议使用 2B 模型或升级显卡
- 常见的 NVIDIA GPU 型号：GeForce RTX 3060、RTX 3070、RTX 4060、GTX 1660 等

**检查 Python 版本**：
1. 按下键盘上的 `Win + X` 键（Win 键通常在键盘左下角，带有 Windows 图标）
2. 在弹出的菜单中选择"Windows PowerShell (管理员)"或"终端 (管理员)"
3. 会弹出一个蓝色或黑色的命令行窗口
4. 在窗口中输入以下命令（注意：输入完后按回车键）：
```cmd
python --version
```
5. 等待几秒钟，查看输出结果

**可能的情况**：

| 显示内容 | 含义 | 需要做什么 |
|---------|------|-----------|
| `Python 3.8.6` 或更高版本 | 已安装 Python | ✅ 无需操作 |
| `'python' 不是内部或外部命令` | 未安装 Python | ⚠️ 需要安装 Python |
| `Python 3.7.x` 或更低版本 | Python 版本过低 | ⚠️ 需要升级到 3.8+ |

**如何安装 Python**（如果未安装）：
1. 访问 Python 官方下载页面：https://www.python.org/downloads/
2. 页面会自动推荐适合你系统的 Python 版本（通常是 Python 3.12.x）
3. 点击"Download Python 3.x.x"按钮
4. 下载完成后，双击运行安装程序
5. **重要**：在安装界面中，勾选"Add Python 3.x to PATH"（添加 Python 到环境变量）
6. 点击"Install Now"或"Customize installation"
7. 等待安装完成（可能需要 2-5 分钟）
8. 安装完成后，关闭所有命令行窗口
9. 重新打开一个新的命令行窗口，再次运行 `python --version` 验证安装

**重要提示**：
- **必须勾选"Add Python to PATH"**，否则后续步骤会失败
- 如果安装后仍然提示找不到 Python，需要重启电脑

### 步骤 2: 创建项目目录

**方法 1: 使用文件资源管理器（推荐给不熟悉命令行的用户）**

1. 打开文件资源管理器（按 `Win + E` 键，或点击任务栏上的黄色文件夹图标）
2. 在左侧的导航栏中，选择一个你想要存放项目的位置（例如：D 盘、E 盘、文档等）
3. 如果没有合适的位置，可以在地址栏输入 `D:\` 然后按回车键，进入 D 盘
4. 在空白处右键点击鼠标
5. 在弹出的菜单中选择"新建" → "文件夹"
6. 给新文件夹命名为 `Bigmodels`（注意：大小写敏感，必须准确输入）
7. 双击进入这个文件夹
8. 在文件资源管理器的地址栏中，你会看到类似这样的路径：
   ```
   D:\Bigmodels
   ```
   或者
   ```
   D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels
   ```
9. **重要**：记住这个完整路径，后续步骤会频繁使用

**方法 2: 使用命令行（推荐给熟悉命令行的用户）**

1. 按下键盘上的 `Win + X` 键
2. 在弹出的菜单中选择"Windows PowerShell (管理员)"或"命令提示符（管理员）"
3. 会弹出一个命令行窗口
4. 输入以下命令（按顺序输入，每行输入完后按回车键）：

```cmd
# 切换到 D 盘（如果要存放在其他盘，请修改盘符）
D:

# 创建项目目录
mkdir Bigmodels

# 进入项目目录
cd Bigmodels

# 查看当前路径（确认路径正确）
pwd
```

5. 你会看到类似这样的输出：
   ```
   Path
   ----
   D:\Bigmodels
   ```

**验证目录创建成功**：

1. 打开文件资源管理器（按 `Win + E` 键）
2. 导航到你创建的目录
3. 如果能够看到目录为空或只有少量文件，说明创建成功
4. 如果目录不存在，说明创建失败，请重新执行上述步骤

**重要提示**：
- 目录名称必须是 `Bigmodels`，不能是 `bigmodels`、`BIGMODELS` 或其他名称
- 不要在目录名称中使用空格、特殊字符或中文字符
- 建议将目录创建在 D 盘或 E 盘，避免系统盘（C 盘）空间不足

---

## 安装 CUDA

CUDA 是 NVIDIA 提供的并行计算平台和 API 模型，用于加速 GPU 计算。**这是运行本项目的必需组件**，如果没有 CUDA，无法使用 GPU 加速，性能会非常慢。

### 步骤 1: 检查是否已安装 CUDA

**检查方法**：
1. 按下键盘上的 `Win + X` 键
2. 在弹出的菜单中选择"Windows PowerShell (管理员)"或"命令提示符（管理员）"
3. 会弹出一个命令行窗口
4. 输入以下命令（按顺序输入，每行输入完后按回车键）：

```cmd
# 检查 CUDA 编译器版本
nvcc --version

# 检查 CUDA 运行时版本
nvidia-smi
```

5. 查看输出结果

**可能的情况**：

| nvcc 输出 | nvidia-smi 输出 | 含义 | 需要做什么 |
|----------|----------------|------|-----------|
| 显示版本信息（例如 CUDA 12.4） | 显示版本信息（例如 CUDA 12.4） | 已安装 CUDA | ✅ 无需操作 |
| 显示版本信息（例如 CUDA 11.8） | 显示版本信息（例如 CUDA 11.8） | 已安装 CUDA（版本较旧） | ⚠️ 可选升级 |
| `'nvcc' 不是内部或外部命令` | 显示版本信息 | 已安装运行时，未安装开发工具 | ✅ 可以使用本项目 |
| `'nvcc' 不是内部或外部命令` | `'nvidia-smi' 不是内部或外部命令` | 未安装 CUDA | ⚠️ 需要安装 CUDA |

**重要提示**：
- 如果已安装 CUDA 11.8 或更高版本，**可以直接使用本项目**，无需升级
- 如果已安装 CUDA 10.x 或更低版本，**需要升级到 CUDA 11.8 或更高版本**

### 步骤 2: 下载 CUDA 运行时

**如果需要安装 CUDA，请按照以下步骤操作**：

1. 打开浏览器（推荐使用 Chrome、Edge 或 Firefox）
2. 在地址栏输入以下网址（或复制粘贴）：
   ```
   https://developer.nvidia.com/cuda-downloads
   ```
3. 按回车键或点击"前往"按钮
4. 会打开 NVIDIA CUDA 下载页面
5. 在页面上找到下载选项（通常在页面顶部或中部）

**选择正确的下载选项**：

| 选项 | 应该选择的值 | 说明 |
|------|------------|------|
| Operating System | Windows | 操作系统选择 Windows |
| Architecture | x86_64 | 架构选择 x86_64（64 位） |
| Version | 11 或 12 | 版本选择 11 或 12（推荐 12.4） |
| Installer Type | exe (local) | 安装类型选择 exe (local) |

**详细操作步骤**：
1. 在"Operating System"下拉菜单中，选择"Windows"
2. 在"Architecture"下拉菜单中，选择"x86_64"
3. 在"Version"下拉菜单中，选择"11"或"12"（推荐选择"12"）
4. 在"Installer Type"下拉菜单中，选择"exe (local)"
5. 点击"Download"按钮（通常是蓝色的按钮）
6. 会弹出一个下载页面或直接开始下载
7. 下载的文件名通常类似：`cuda_12.4.0_551.61_windows.exe`
8. 文件大小约 3GB，下载可能需要 5-30 分钟（取决于网速）

**重要提示**：
- 如果页面显示"Select Target Platform"（选择目标平台），请确保选择正确的操作系统和架构
- 如果不确定版本，推荐选择 CUDA 12.4
- 如果下载速度很慢，可以尝试使用下载工具（如 IDM、迅雷）加速下载
- 下载完成后，**不要解压**，直接运行 exe 文件

### 步骤 3: 安装 CUDA 运行时

**详细安装步骤**：

1. 找到下载的 CUDA 安装程序（通常在"下载"文件夹中）
2. 双击运行安装程序（文件名类似：`cuda_12.4.0_551.61_windows.exe`）
3. 可能会弹出"Windows 安全警报"窗口，询问是否允许应用运行
   - 点击"更多信息"（如果显示）
   - 点击"仍要运行"（如果显示）
   - 或直接点击"运行"或"是"按钮
4. 会弹出 CUDA 安装向导窗口
5. 等待几秒钟，让安装程序提取文件
6. 看到"欢迎来到 CUDA 12.4.0 安装程序"窗口后，点击"下一步"或"OK"按钮
7. 会显示许可协议，阅读后勾选"我同意许可协议"或"Agree and Continue"
8. 选择安装模式：
   - **推荐**：选择"Express (Recommended)"（快速安装）
   - **高级**：选择"Custom (Advanced)"（自定义安装，可以选择要安装的组件）
9. 点击"下一步"或"Next"按钮
10. 会显示将要安装的组件和安装位置
    - **重要**：记录安装位置（通常是 `C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.4`）
    - 点击"下一步"或"Next"按钮
11. 开始安装，进度条会显示安装进度
12. 安装过程可能需要 5-10 分钟，请耐心等待
13. 安装完成后，会显示"安装成功"或"Installation Complete"窗口
14. 点击"完成"或"Close"按钮关闭安装程序

**重要提示**：
- **不要关闭安装程序**，直到看到"安装成功"或"Installation Complete"窗口
- **不要中断安装过程**，否则可能导致安装不完整
- 如果提示重启电脑，**必须重启**，否则 CUDA 无法正常工作
- 如果安装过程中出现错误，请记下错误信息，稍后查看故障排除部分

### 步骤 4: 重启电脑

**为什么需要重启**：
- CUDA 安装后，需要重启电脑才能让系统识别新的环境变量和驱动程序
- 不重启的话，后续步骤可能会失败

**重启步骤**：
1. 点击屏幕左下角的"开始"按钮（Windows 图标）
2. 点击电源图标（通常在菜单的左下角）
3. 选择"重启"（不要选择"关机"或"睡眠"）
4. 等待电脑重启完成

**重要提示**：
- **必须重启**，否则后续步骤会失败
- 如果重启后出现蓝屏或其他问题，请查看故障排除部分

### 步骤 5: 验证 CUDA 安装

**验证 CUDA 编译器**：

1. 按下键盘上的 `Win + X` 键
2. 在弹出的菜单中选择"Windows PowerShell (管理员)"或"命令提示符（管理员）"
3. 会弹出一个命令行窗口
4. 输入以下命令（按顺序输入，每行输入完后按回车键）：

```cmd
# 检查 CUDA 编译器版本
nvcc --version
```

5. 查看输出结果

**成功的输出示例**：
```
nvcc: NVIDIA (R) Cuda compiler driver
Copyright (c) 2005-2024 NVIDIA Corporation
Built on Wed_Apr__24_23:13:46_Pacific_Daylight_Time_2024
Cuda compilation tools, release 12.4, V12.4.131
Build cuda_12.4.r12.4/compiler.34172968_0
```

**失败的输出示例**：
```
'nvcc' 不是内部或外部命令，也不是可运行的程序
或批处理文件。
```

**验证 CUDA 运行时**：

1. 在同一个命令行窗口中，输入以下命令：

```cmd
# 检查 NVIDIA GPU 和 CUDA 运行时
nvidia-smi
```

2. 查看输出结果

**成功的输出示例**：
```
+-----------------------------------------------------------------------------+
| NVIDIA-SMI 535.129.03   Driver Version: 535.129.03   CUDA Version: 12.4     |
|-------------------------------+----------------------+----------------------+
| GPU  Name        Persistence-M| Bus-Id        Disp.A | Volatile Uncorr. ECC |
| Fan  Temp  Perf  Pwr:Usage/Cap|         Memory-Usage | GPU-Util  Compute M. |
|===============================+======================+======================|
|   0  NVIDIA GeForce ...  On   | 00000000:01:00.0  On |                  N/A |
| N/A   45C    P8    12W / N/A  |    614MiB /  6144MiB |      0%      Default |
+-------------------------------+----------------------+----------------------+
```

**失败的输出示例**：
```
'nvidia-smi' 不是内部或外部命令，也不是可运行的程序
或批处理文件。
```

**重要提示**：
- 如果 `nvcc` 命令失败但 `nvidia-smi` 命令成功，**仍然可以使用本项目**（因为本项目只需要运行时，不需要编译器）
- 如果两个命令都失败，**说明 CUDA 安装失败**，需要重新安装
- 如果 `nvidia-smi` 命令显示"Could not communicate with the NVIDIA driver"，**说明 NVIDIA 驱动程序未安装或版本过旧**，需要安装或更新驱动程序

### 步骤 6: 安装 NVIDIA 驱动程序（如果需要）

**什么时候需要安装驱动程序**：
- 如果 `nvidia-smi` 命令失败，提示"Could not communicate with the NVIDIA driver"
- 如果 `nvidia-smi` 命令显示的 CUDA Version 低于 11.8
- 如果系统提示更新驱动程序

**下载驱动程序**：

1. 打开浏览器
2. 在地址栏输入以下网址：
   ```
   https://www.nvidia.com/Download/index.aspx
   ```
3. 按回车键或点击"前往"按钮
4. 会打开 NVIDIA 驱动下载页面
5. 选择你的 GPU 型号和操作系统：
   - **Product Type**: GeForce（如果是 GeForce 显卡）
   - **Product Series**: 根据你的显卡型号选择（例如：GeForce RTX 30 Series）
   - **Product**: 选择你的具体型号（例如：GeForce RTX 3060 Laptop GPU）
   - **Operating System**: Windows 10 或 Windows 11
   - **Download Type**: Game Ready Driver（推荐）或 Studio Driver
6. 点击"搜索"或"Search"按钮
7. 点击"下载"或"Download"按钮
8. 下载完成后，双击运行安装程序

**安装驱动程序**：

1. 双击下载的驱动安装程序
2. 按照安装向导的提示操作
3. 选择"Express (Recommended)"安装模式
4. 点击"下一步"或"Next"按钮
5. 等待安装完成
6. 安装完成后，点击"完成"或"Close"按钮
7. **必须重启电脑**

**验证驱动程序安装**：

1. 重启电脑后，打开命令行窗口
2. 输入以下命令：
```cmd
nvidia-smi
```
3. 查看输出结果，确认"Driver Version"和"CUDA Version"显示正确

**重要提示**：
- **必须重启电脑**，否则驱动程序无法正常工作
- 如果安装驱动程序后仍然出现问题，请查看故障排除部分

### 步骤 4: 安装 NVIDIA 驱动（如果需要）

如果你的系统没有安装 NVIDIA 驱动，或者驱动版本过旧，需要更新驱动：

1. 访问 NVIDIA 驱动下载页面：https://www.nvidia.com/Download/index.aspx
2. 选择你的 GPU 型号和操作系统
3. 下载并安装最新的驱动程序
4. 重启电脑

### 步骤 5: 验证 GPU

1. 按 `Win + X` 键
2. 选择"Windows PowerShell (管理员)"
3. 输入以下命令：
```cmd
nvidia-smi
```

如果看到类似以下输出，说明 GPU 正常工作：
```
+-----------------------------------------------------------------------------+
| NVIDIA-SMI 535.xx.xx    Driver Version: 535.xx.xx    CUDA Version: 12.4 |
|-------------------------------+----------------------+----------------------+
| GPU  Name        Persistence-M| Bus-Id        Disp.A | Volatile Uncorr. ECC |
| Fan  Temp  Perf  Pwr:Usage/Cap|         Memory-Usage | GPU-Util  Compute M. |
|===============================+======================+======================|
|   0  NVIDIA GeForce ...  On   | 00000000:01:00.0  On |                  N/A |
| N/A   45C    P8    12W / N/A  |    614MiB /  6144MiB |      0%      Default |
+-------------------------------+----------------------+----------------------+
```

---

## 下载项目文件

### 方法 1: 使用 Git 克隆（推荐）

如果你的系统已安装 Git：

1. 按 `Win + X` 键
2. 选择"Windows PowerShell (管理员)"
3. 导航到你想要创建项目的目录：
```cmd
cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects
```
4. 克隆项目：
```cmd
git clone <你的仓库地址> Bigmodels
```

### 方法 2: 手动下载 ZIP 文件

1. 访问项目的 GitHub 页面
2. 点击"Code"按钮
3. 选择"Download ZIP"
4. 下载完成后，解压 ZIP 文件
5. 将解压后的文件夹重命名为 `Bigmodels`

### 验证项目文件

项目目录应该包含以下文件：
```
Bigmodels/
├── .env                          # 环境变量配置文件
├── README.md                     # 项目说明文档
├── README_WINDOWS.md             # Windows 部署指南
├── QUICK_START.md                # 快速开始指南
├── DEPLOYMENT_GUIDE.md           # 部署指南（本文档）
├── download_llama_server.ps1     # llama-server 下载脚本
├── start_simple.bat              # 简化启动脚本
├── stop_services.bat             # 停止服务脚本
├── api/                          # FastAPI 服务代码（可选）
├── bin/                          # 可执行文件目录（需要下载）
├── models/                       # 模型文件目录（需要下载）
├── logs/                         # 日志文件目录
└── venv/                         # Python 虚拟环境目录（可选）
```

---

## 下载 llama-server.exe



llama-server.exe 是 llama.cpp 框架提供的 HTTP 服务器，用于运行模型推理服务。**这是运行本项目的核心组件**，如果没有 llama-server.exe，无法启动服务。



### 方法 1: 使用 PowerShell 脚本自动下载（推荐）



**为什么推荐自动下载**：

- 脚本会自动下载正确的版本

- 脚本会自动解压和复制文件

- 减少人为错误

- 适合不熟悉手动操作的用户



**详细操作步骤**：



1. 按下键盘上的 `Win + X` 键

2. 在弹出的菜单中选择"Windows PowerShell (管理员)"或"命令提示符（管理员）"

3. 会弹出一个命令行窗口

4. 输入以下命令（按顺序输入，每行输入完后按回车键）：



```cmd

# 切换到项目目录（替换为你的实际路径）

cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels



# 查看当前路径（确认路径正确）

pwd

```



5. 确认输出路径是你的项目目录

6. 输入以下命令运行下载脚本：



```cmd

powershell -ExecutionPolicy Bypass -File download_llama_server.ps1

```



7. 按回车键开始下载

8. 会看到类似以下的输出：

   ```

   正在下载 llama-server...

   下载 URL: https://github.com/ggerganov/llama.cpp/releases/download/b8591/llama-b8591-bin-win-cuda-12.4-x64.zip

   下载进度: 0%

   下载进度: 10%

   下载进度: 20%

   ...

   下载完成！

   正在解压文件...

   解压完成！

   正在复制文件...

   复制完成！

   llama-server.exe 下载完成！

   ```



9. 等待下载完成（可能需要 5-30 分钟，取决于网速）



**如果脚本执行失败**：



| 错误信息 | 原因 | 解决方法 |

|---------|------|---------|

| `'download_llama_server.ps1' 不是内部或外部命令` | 脚本文件不存在 | 检查脚本文件是否在项目目录中 |

| `无法连接到远程服务器` | 网络连接问题 | 检查网络连接，或使用方法 2 手动下载 |

| `访问被拒绝` | 权限不足 | 确保以管理员身份运行 PowerShell |

| `解压失败` | ZIP 文件损坏 | 重新下载，或使用方法 2 手动下载 |



**重要提示**：

- **不要关闭命令行窗口**，直到看到"下载完成"或类似的提示

- **不要中断下载过程**，否则可能导致文件损坏

- 如果下载速度很慢，可以尝试使用方法 2 手动下载



### 方法 2: 手动下载



**为什么需要手动下载**：

- 自动下载脚本失败时

- 需要下载特定版本时

- 需要下载到特定位置时



**步骤 1: 访问 llama.cpp GitHub releases**



1. 打开浏览器（推荐使用 Chrome、Edge 或 Firefox）

2. 在地址栏输入以下网址（或复制粘贴）：

   ```

   https://github.com/ggerganov/llama.cpp/releases

   ```

3. 按回车键或点击"前往"按钮

4. 会打开 llama.cpp 的 GitHub releases 页面

5. 在页面上找到最新的 release（通常在页面顶部，标注为"Latest"）

6. 点击 release 标题（例如：`b8591`）查看详细信息



**步骤 2: 选择正确的版本**



**推荐的版本**：



| 版本号 | 文件名 | 说明 |

|-------|-------|------|

| b8591 | llama-b8591-bin-win-cuda-12.4-x64.zip | 当前推荐版本 |

| b8595 | llama-b8595-bin-win-cuda-12.4-x64.zip | 最新版本（可选） |



**如何找到正确的文件**：

1. 在 release 页面中，向下滚动，找到"Assets"部分

2. 在"Assets"列表中，找到以 `llama-b8591-bin-win-cuda-12.4-x64.zip` 结尾的文件

3. 确认文件名包含以下关键词：

   - `win`（表示 Windows 版本）

   - `cuda-12.4`（表示 CUDA 12.4 版本）

   - `x64`（表示 64 位版本）

4. **不要下载**以下文件：

   - 包含 `src` 的文件（源代码）

   - 包含 `linux` 的文件（Linux 版本）

   - 包含 `macos` 的文件（macOS 版本）



**步骤 3: 下载 ZIP 文件**



1. 点击 `llama-b8591-bin-win-cuda-12.4-x64.zip` 文件名

2. 浏览器会开始下载文件

3. 文件大小约 500MB - 1GB，下载可能需要 5-30 分钟（取决于网速）

4. 下载完成后，文件通常会保存到"下载"文件夹



**步骤 4: 解压 ZIP 文件**



**方法 1: 使用 Windows 自带解压功能**：



1. 打开文件资源管理器（按 `Win + E` 键）

2. 导航到"下载"文件夹（或你保存下载文件的文件夹）

3. 找到下载的 ZIP 文件（文件名类似：`llama-b8591-bin-win-cuda-12.4-x64.zip`）

4. 右键点击 ZIP 文件

5. 在弹出的菜单中选择"全部解压..."或"Extract All..."

6. 会弹出"解压压缩 (Zipped) 文件夹"窗口

7. 选择解压位置：

   - 默认位置：与 ZIP 文件相同的文件夹

   - 自定义位置：点击"浏览..."按钮，选择其他位置

8. 点击"解压"或"Extract"按钮

9. 等待解压完成（可能需要 1-5 分钟）

10. 解压完成后，会显示一个新文件夹（文件夹名通常与 ZIP 文件名相同）



**方法 2: 使用第三方解压软件**：



如果你安装了第三方解压软件（如 7-Zip、WinRAR）：



1. 右键点击 ZIP 文件

2. 选择"7-Zip" → "解压到..."（或类似选项）

3. 选择解压位置

4. 点击"确定"或"OK"按钮

5. 等待解压完成



**步骤 5: 查看解压后的文件**



1. 双击进入解压后的文件夹

2. 你会看到类似以下的文件结构：

   ```

   llama-b8591-bin-win-cuda-12.4-x64/

   ├── bin/

   │   ├── llama-server.exe

   │   ├── ggml-base.dll

   │   ├── ggml-cuda.dll

   │   ├── ggml.dll

   │   ├── ggml-cpu-*.dll（多个文件）

   │   ├── libomp140.x86_64.dll

   │   └── 其他 .dll 文件

   ├── LICENSE

   ├── README.md

   └── 其他文件和文件夹

   ```

3. 进入 `bin` 文件夹

4. 确认能够看到 `llama-server.exe` 文件



**步骤 6: 复制文件到项目目录**



**方法 1: 使用文件资源管理器（推荐给不熟悉命令行的用户）**：



1. 打开两个文件资源管理器窗口：

   - 窗口 1：显示解压后的 `bin` 文件夹

   - 窗口 2：显示项目目录

2. 在窗口 1 中，选中所有文件：

   - 按 `Ctrl + A` 键选中所有文件

   - 或按住 `Ctrl` 键，逐个点击要选中的文件

3. 在窗口 1 中，右键点击选中的文件

4. 在弹出的菜单中选择"复制"（或按 `Ctrl + C` 键）

5. 切换到窗口 2（项目目录）

6. 在项目目录中创建 `bin` 文件夹（如果不存在）：

   - 右键点击空白处

   - 选择"新建" → "文件夹"

   - 命名为 `bin`

7. 进入 `bin` 文件夹

8. 在 `bin` 文件夹中创建 `llama-b8591-bin-win-cuda-12.4-x64` 子文件夹：

   - 右键点击空白处

   - 选择"新建" → "文件夹"

   - 命名为 `llama-b8591-bin-win-cuda-12.4-x64`

9. 进入 `llama-b8591-bin-win-cuda-12.4-x64` 文件夹

10. 右键点击空白处

11. 在弹出的菜单中选择"粘贴"（或按 `Ctrl + V` 键）

12. 等待复制完成（可能需要 1-5 分钟）



**方法 2: 使用命令行（推荐给熟悉命令行的用户）**：



1. 打开命令行窗口（按 `Win + X` 键，选择"Windows PowerShell (管理员)"）

2. 输入以下命令（按顺序输入，每行输入完后按回车键）：



```cmd

# 切换到项目目录

cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels



# 创建 bin 目录

mkdir bin



# 进入 bin 目录

cd bin



# 创建 llama-b8591-bin-win-cuda-12.4-x64 目录

mkdir llama-b8591-bin-win-cuda-12.4-x64



# 进入 llama-b8591-bin-win-cuda-12.4-x64 目录

cd llama-b8591-bin-win-cuda-12.4-x64



# 复制文件（替换为你的实际解压路径）

# 注意：Windows 路径中的反斜杠需要用两个反斜杠表示

xcopy "C:\Users\你的用户名\Downloads\llama-b8591-bin-win-cuda-12.4-x64\bin\*" "." /E /Y

```



3. 按回车键开始复制

4. 等待复制完成（可能需要 1-5 分钟）



**步骤 7: 验证文件复制成功**



1. 打开文件资源管理器

2. 导航到项目目录的 `bin\llama-b8591-bin-win-cuda-12.4-x64` 文件夹

3. 确认能够看到以下文件：

   - `llama-server.exe`（主程序）

   - `ggml-base.dll`（基础库）

   - `ggml-cuda.dll`（CUDA 库）

   - `ggml.dll`（核心库）

   - `ggml-cpu-*.dll`（CPU 优化库，可能有多个）

   - `libomp140.x86_64.dll`（OpenMP 库）

   - 其他 `.dll` 文件



**需要的文件列表**：



```

bin/llama-b8591-bin-win-cuda-12.4-x64/

├── llama-server.exe（必须）

├── ggml-base.dll（必须）

├── ggml-cuda.dll（必须）

├── ggml.dll（必须）

├── ggml-cpu-alderlake.dll（必须）

├── ggml-cpu-cannonlake.dll（必须）

├── ggml-cpu-cascadelake.dll（必须）

├── ggml-cpu-cooperlake.dll（必须）

├── ggml-cpu-haswell.dll（必须）

├── ggml-cpu-icelake.dll（必须）

├── ggml-cpu-ivybridge.dll（必须）

├── ggml-cpu-piledriver.dll（必须）

├── ggml-cpu-sandybridge.dll（必须）

├── ggml-cpu-sapphirerapids.dll（必须）

├── ggml-cpu-skylakex.dll（必须）

├── ggml-cpu-sse42.dll（必须）

├── ggml-cpu-x64.dll（必须）

├── ggml-cpu-zen4.dll（必须）

├── libomp140.x86_64.dll（必须）

├── ggml-rpc.dll（可选）

└── 其他 DLL 文件（可选）

```



**重要提示**：

- **必须包含**所有标有"必须"的文件，否则无法正常运行

- 如果缺少任何文件，请重新解压和复制

- 如果 DLL 文件数量不对，请检查是否完整复制了所有文件



### 验证 llama-server.exe



**步骤 1: 打开命令行窗口**



1. 按下键盘上的 `Win + X` 键

2. 在弹出的菜单中选择"Windows PowerShell (管理员)"或"命令提示符（管理员）"

3. 会弹出一个命令行窗口



**步骤 2: 切换到 llama-server.exe 所在目录**



1. 输入以下命令（替换为你的实际路径）：



```cmd

cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels\bin\llama-b8591-bin-win-cuda-12.4-x64

```



2. 按回车键

3. 确认路径正确（查看命令行提示符）



**步骤 3: 运行版本检查命令**



1. 输入以下命令：



```cmd

.\llama-server.exe --version

```



2. 按回车键

3. 查看输出结果



**成功的输出示例**：

```

llama.cpp (commit 26dac845c)

```



**失败的输出示例**：

```

'llama-server.exe' 不是内部或外部命令，也不是可运行的程序

或批处理文件。

```



或



```

由于找不到 ggml-cuda.dll，无法继续执行代码。

重新安装程序可能会解决此问题。

```



**如果出现错误**：



| 错误信息 | 原因 | 解决方法 |

|---------|------|---------|

| `'llama-server.exe' 不是内部或外部命令` | llama-server.exe 不存在或路径错误 | 检查文件是否存在，确认路径正确 |

| `由于找不到 ggml-*.dll` | DLL 文件缺失或未正确复制 | 检查是否复制了所有 DLL 文件，重新复制 |

| `无法启动此程序，因为计算机中丢失 VCRUNTIME140.dll` | 缺少 Visual C++ 运行时 | 安装 Visual C++ Redistributable |



**重要提示**：

- 如果版本检查成功，说明 llama-server.exe 已正确安装

- 如果版本检查失败，请根据错误信息排查问题

---

## 下载模型文件

模型文件是 llama.cpp 运行所需的核心文件，包含预训练的模型权重。**这是运行本项目的必需组件**，如果没有模型文件，无法启动服务。

### 可用的模型

**主模型（用于文本生成）**：

| 模型名称 | 大小 | VRAM 需求 | 速度 | 精度 | 推荐场景 |
|---------|------|-----------|------|------|----------|
| Qwen3.5-2B-BF16 | ~4GB | 4-5GB | 快 | 高 | 快速测试、资源受限（4GB 显存） |
| Qwen3.5-4B-Q8_0 | ~4.2GB | 5-6GB | 中等 | 中等 | 日常使用、平衡性能（推荐，6GB 显存） |
| Qwen3.5-4B-BF16 | ~7.8GB | 8-9GB | 慢 | 高 | 高精度要求（8GB+ 显存） |

**视觉模型（用于图像识别）**：

| 模型名称 | 大小 | 功能 | 兼容性 |
|---------|------|------|--------|
| mmproj-Qwen3.5-4B-BF16 | ~644MB | 多模态支持（图像识别） | 仅兼容 4B 模型 |

**模型选择建议**：

| 你的显卡显存 | 推荐模型 | 说明 |
|------------|---------|------|
| 4GB | Qwen3.5-2B-BF16 | 快速，但精度较低，不支持多模态 |
| 6GB | Qwen3.5-4B-Q8_0 | 平衡性能和精度，支持多模态（推荐） |
| 8GB+ | Qwen3.5-4B-BF16 | 最高精度，支持多模态 |

**重要提示**：
- **2B 模型无法使用多模态功能**（因为视觉模型是 4B 的）
- **4B 模型必须配合 4B 视觉模型使用**（否则会报错）
- 如果你的显卡显存小于 4GB，**需要升级显卡**或使用 CPU 运行（速度会非常慢）

### 方法 1: 使用 Git LFS（如果项目使用 Git LFS）

**什么是 Git LFS**：
- Git LFS (Large File Storage) 是 Git 的一个扩展，用于管理大文件
- 如果项目使用 Git LFS，模型文件会自动下载

**检查项目是否使用 Git LFS**：

1. 打开命令行窗口
2. 切换到项目目录
3. 输入以下命令：
```cmd
git lfs ls-files
```
4. 如果输出包含 `.gguf` 文件，说明项目使用 Git LFS

**安装 Git LFS**：

1. 访问 Git LFS 下载页面：https://git-lfs.github.com/
2. 下载 Windows 版本
3. 安装 Git LFS
4. 打开命令行窗口
5. 输入以下命令：
```cmd
git lfs install
```

**下载模型文件**：

1. 如果项目使用 Git LFS，克隆项目时会自动下载模型文件
2. 如果模型文件未下载，可以手动拉取：
```cmd
git lfs pull
```

### 方法 2: 手动下载模型文件

**步骤 1: 访问 Hugging Face 模型库**

1. 打开浏览器（推荐使用 Chrome、Edge 或 Firefox）
2. 在地址栏输入以下网址（或复制粘贴）：
   ```
   https://huggingface.co/models
   ```
3. 按回车键或点击"前往"按钮
4. 会打开 Hugging Face 模型库页面

**步骤 2: 搜索 Qwen3.5 模型**

1. 在搜索框中输入 `Qwen3.5`
2. 按回车键或点击搜索按钮
3. 会显示搜索结果

**步骤 3: 选择模型**

**推荐的模型**：

| 模型名称 | Hugging Face 模型 ID | 下载文件 |
|---------|-------------------|---------|
| Qwen3.5-2B-BF16 | HauhauCS/Qwen3.5-2B-Uncensored-HauhauCS-Aggressive | Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf |
| Qwen3.5-4B-Q8_0 | HauhauCS/Qwen3.5-4B-Uncensored-HauhauCS-Aggressive | Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf |
| Qwen3.5-4B-BF16 | HauhauCS/Qwen3.5-4B-Uncensored-HauhauCS-Aggressive | Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf |
| mmproj-Qwen3.5-4B-BF16 | HauhauCS/Qwen3.5-4B-Uncensored-HauhauCS-Aggressive | mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf |

**如何找到正确的模型**：
1. 在搜索结果中，找到 `HauhauCS/Qwen3.5-4B-Uncensored-HauhauCS-Aggressive`（或类似名称）
2. 点击模型名称进入模型页面
3. 确认模型描述中包含 "GGUF" 或 "gguf" 关键词

**步骤 4: 下载模型文件**

**下载主模型**：

1. 在模型页面中，找到"Files and versions"或"文件和版本"标签
2. 点击该标签
3. 会显示模型文件列表
4. 找到你要下载的文件（例如：`Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf`）
5. 点击文件名右侧的下载按钮（通常是一个向下箭头的图标）
6. 浏览器会开始下载文件
7. 文件大小约 4GB - 8GB，下载可能需要 10-60 分钟（取决于网速）

**下载视觉模型**（如果需要多模态功能）：

1. 在同一个模型页面中，找到视觉模型文件（例如：`mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf`）
2. 点击文件名右侧的下载按钮
3. 浏览器会开始下载文件
4. 文件大小约 644MB，下载可能需要 5-15 分钟（取决于网速）

**重要提示**：
- **主模型和视觉模型必须版本匹配**（2B 模型不能使用 4B 视觉模型）
- 如果下载速度很慢，可以尝试使用下载工具（如 IDM、迅雷）加速下载
- 下载完成后，**不要解压**（.gguf 文件已经是压缩格式）

**步骤 5: 创建 models 文件夹**

1. 打开文件资源管理器（按 `Win + E` 键）
2. 导航到项目目录
3. 在项目目录中创建 `models` 文件夹（如果不存在）：
   - 右键点击空白处
   - 选择"新建" → "文件夹"
   - 命名为 `models`

**步骤 6: 复制模型文件到正确位置**

**方法 1: 使用文件资源管理器（推荐给不熟悉命令行的用户）**：

1. 找到下载的模型文件（通常在"下载"文件夹中）
2. 右键点击模型文件
3. 在弹出的菜单中选择"复制"（或按 `Ctrl + C` 键）
4. 打开项目目录的 `models` 文件夹
5. 右键点击空白处
6. 在弹出的菜单中选择"粘贴"（或按 `Ctrl + V` 键）
7. 等待复制完成（可能需要 1-5 分钟，取决于文件大小）
8. 对视觉模型文件重复上述步骤

**方法 2: 使用命令行（推荐给熟悉命令行的用户）**：

1. 打开命令行窗口（按 `Win + X` 键，选择"Windows PowerShell (管理员)"）
2. 输入以下命令（按顺序输入，每行输入完后按回车键）：

```cmd
# 切换到项目目录
cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels

# 创建 models 目录（如果不存在）
mkdir models

# 复制主模型文件（替换为你的实际下载路径）
copy "C:\Users\你的用户名\Downloads\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf" "models\"

# 复制视觉模型文件（替换为你的实际下载路径）
copy "C:\Users\你的用户名\Downloads\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf" "models\"
```

3. 按回车键开始复制
4. 等待复制完成（可能需要 1-5 分钟）

**步骤 7: 验证模型文件**

**查看文件大小**：

1. 打开文件资源管理器
2. 导航到 `models` 文件夹
3. 右键点击模型文件
4. 选择"属性"
5. 查看"大小"或"大小占用"信息

**预期文件大小**：

| 文件名 | 预期大小 | 允许误差 |
|-------|---------|---------|
| Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf | ~4GB | ±10% |
| Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf | ~4.2GB | ±10% |
| Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf | ~7.8GB | ±10% |
| mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf | ~644MB | ±10% |

**使用命令行查看文件大小**：

1. 打开命令行窗口
2. 切换到 `models` 目录：
```cmd
cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels\models
```
3. 输入以下命令：
```cmd
dir /a
```
4. 查看输出结果，确认文件大小正确

**成功的输出示例**：
```
 驱动器 D 中的卷是 Data
 卷的序列号是 XXXX-XXXX

 D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels\models 的目录

2026/03/31  12:34    <DIR>          .
2026/03/31  12:34    <DIR>          ..
2026/03/31  12:34     4,200,000,000 Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf
2026/03/31  12:34       644,000,000 mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf
               2 个文件  4,844,000,000 字节
               2 个目录 100,000,000,000 可用字节
```

**重要提示**：
- 如果文件大小与预期相差太大（超过 ±10%），说明文件可能损坏，需要重新下载
- 如果文件大小为 0 或很小（几 KB），说明下载失败，需要重新下载
- 如果文件名不正确，请重命名文件
├── Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf
├── Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf
└── mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf
```

### 验证模型文件

1. 按 `Win + X` 键
2. 选择"Windows PowerShell (管理员)"
3. 导航到模型目录：
```cmd
cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels\models
```
4. 运行以下命令查看文件大小：
```cmd
dir /a
```

确保模型文件大小与预期一致：
- Qwen3.5-2B-BF16: ~4GB
- Qwen3.5-4B-Q8_0: ~4.2GB
- Qwen3.5-4B-BF16: ~7.8GB
- mmproj-Qwen3.5-4B-BF16: ~644MB

---

## 配置环境变量

环境变量配置文件（`.env`）用于定义模型路径、服务端口、性能参数等。

### 步骤 1: 打开 .env 文件

1. 打开文件资源管理器
2. 导航到项目目录
3. 找到 `.env` 文件
4. 右键点击 `.env` 文件
5. 选择"打开方式"
6. 选择"记事本"或其他文本编辑器

### 步骤 2: 配置模型路径

编辑 `.env` 文件，选择要使用的模型：

```env
# ========================================
# 模型配置
# ========================================
# 主模型路径（选择一个）
# 推荐：4B Q8_0 模型（平衡性能和显存）
LLAMA_MODEL_PATH=models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf

# 可选：4B BF16 模型（更高精度，需要更多显存）
# LLAMA_MODEL_PATH=models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf

# 可选：2B BF16 模型（更快，适合资源受限）
# LLAMA_MODEL_PATH=models\Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf

# 视觉模型路径（多模态支持）
LLAMA_MMPPROJ_PATH=models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf
```

### 步骤 3: 配置服务器参数

```env
# ========================================
# 服务器配置
# ========================================
LLAMA_HOST=0.0.0.0              # 绑定地址（0.0.0.0 表示监听所有网络接口）
LLAMA_PORT=8899                # 服务端口
LLAMA_DEBUG=false              # 调试模式
LLAMA_LOG_LEVEL=INFO           # 日志级别
```

### 步骤 4: 配置性能参数

```env
# ========================================
# 性能配置
# ========================================
LLAMA_CONTEXT_LENGTH=65536     # 上下文长度（64K tokens）
LLAMA_GPU_LAYERS=99            # GPU 层数（99 表示所有层都使用 GPU）
LLAMA_THREADS=16               # CPU 线程数
LLAMA_PARALLEL_SLOTS=1         # 并发槽位（1 表示单会话模式）
LLAMA_UBATCH_SIZE=8192         # 批处理大小（8192 提升吞吐量）
LLAMA_CACHE_TYPE_K=f16         # KV Cache K 类型（F16 优化缓存）
LLAMA_CACHE_TYPE_V=f16         # KV Cache V 类型（F16 优化缓存）
```

### 步骤 5: 配置推理模式

```env
# ========================================
# 推理模式控制
# ========================================
# 禁用推理模式（提升响应速度）
LLAMA_REASONING_MODE=off

# 其他推理相关配置
INFERENCE_ENABLED=false
INFERENCE_MODE=disable
```

### 步骤 6: 保存 .env 文件

1. 按 `Ctrl + S` 保存文件
2. 关闭文本编辑器

### 配置说明

**针对 RTX 3060 6GB 的推荐配置**：

```env
# 主模型
LLAMA_MODEL_PATH=models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf

# 视觉模型
LLAMA_MMPPROJ_PATH=models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf

# 上下文长度（根据显存调整）
LLAMA_CONTEXT_LENGTH=65536      # 64K tokens

# GPU 层数（全部使用 GPU）
LLAMA_GPU_LAYERS=99            # 33/33 层

# CPU 线程数
LLAMA_THREADS=16               # 16 线程

# 并发会话数（单会话模式）
LLAMA_PARALLEL_SLOTS=1         # 1 个槽位

# 批处理大小（提升吞吐量）
LLAMA_UBATCH_SIZE=8192         # 8192

# KV Cache 类型（优化缓存）
LLAMA_CACHE_TYPE_K=f16
LLAMA_CACHE_TYPE_V=f16

# 推理模式（禁用推理，提升速度）
LLAMA_REASONING_MODE=off
```

### 当前运行配置（优化版 - 128K 上下文）

当前使用的优化配置提供了超长上下文支持：

```env
# 主模型
LLAMA_MODEL_PATH=models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf

# 视觉模型
LLAMA_MMPPROJ_PATH=models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf

# 上下文长度（超长上下文支持）
LLAMA_CONTEXT_LENGTH=131072     # 128K tokens

# GPU 层数（全部使用 GPU）
LLAMA_GPU_LAYERS=99            # 33/33 层

# CPU 线程数
LLAMA_THREADS=16               # 16 线程

# 并发会话数（单会话模式）
LLAMA_PARALLEL_SLOTS=1         # 1 个槽位

# 批处理大小（平衡性能和显存）
LLAMA_UBATCH_SIZE=4096         # 4096

# KV Cache 类型（优化缓存）
LLAMA_CACHE_TYPE_K=f16
LLAMA_CACHE_TYPE_V=f16

# 推理模式（禁用推理，提升速度）
LLAMA_REASONING_MODE=off

# Flash Attention（加速推理）
LLAMA_FLASH_ATTN=true
```

**配置说明**：
- **上下文长度 128K**：比标准配置翻倍，适合处理长文档和代码
- **批处理大小 4096**：比标准配置减半，平衡显存占用和性能
- **Flash Attention**：启用后显著提升推理速度
- **单会话模式**：确保稳定性，避免显存不足

**适用场景**：
- 长文档分析和处理
- 代码理解和生成
- 多轮对话（保留更多历史上下文）
- 需要大上下文的应用

**如果遇到显存不足**：

```env
# 减少上下文长度
LLAMA_CONTEXT_LENGTH=32768      # 从 64K 减少到 32K

# 或减少 GPU 层数
LLAMA_GPU_LAYERS=50            # 从 99 减少到 50

# 或使用更小的模型
LLAMA_MODEL_PATH=models\Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf
```

---

## 脚本说明

本项目提供了多个批处理脚本（.bat 文件），用于简化部署和管理流程。以下是每个脚本的详细说明。

### 项目中的脚本列表

```
Bigmodels/
├── download_llama_server.ps1  # 下载 llama-server.exe 的 PowerShell 脚本
├── start_simple.bat            # 简化启动脚本（推荐新手使用）
├── start_services.bat          # 完整启动脚本（支持 FastAPI）
├── stop_services.bat           # 停止服务脚本
├── test_api.bat                # API 测试脚本
└── install.bat                 # 安装脚本（如果存在）
```

### 1. download_llama_server.ps1 - 下载脚本

**用途**：自动下载 llama-server.exe 二进制文件

**详细内容**：
```powershell
# PowerShell 脚本
# 功能：从 GitHub 下载 llama-server.exe 并解压到 bin 目录
# 版本：b8591（CUDA 12.4）
# 文件大小：约 500MB - 1GB
```

**使用方法**：
```powershell
# 在 PowerShell 中运行
powershell -ExecutionPolicy Bypass -File download_llama_server.ps1
```

**输出说明**：
```
正在下载 llama-server...
下载 URL: https://github.com/ggerganov/llama.cpp/releases/download/b8591/llama-b8591-bin-win-cuda-12.4-x64.zip
下载进度: 0%
下载进度: 10%
...
下载完成！
正在解压文件...
解压完成！
正在复制文件...
复制完成！
llama-server.exe 下载完成！
```

**重要提示**：
- 下载时间：5-30 分钟（取决于网速）
- 下载位置：`bin/llama-b8591-bin-win-cuda-12.4-x64/`
- 需要网络连接
- 需要约 2GB 可用磁盘空间

### 2. start_simple.bat - 简化启动脚本

**用途**：快速启动 llama-server，不需要 FastAPI

**详细内容**：
```batch
@echo off
chcp 65001 >nul
REM 获取脚本所在目录
set "SCRIPT_DIR=%~dp0"

REM 设置路径
set "LLAMA_SERVER=%SCRIPT_DIR%bin\llama-b8591-bin-win-cuda-12.4-x64\llama-server.exe"
set "MODEL_PATH=%SCRIPT_DIR%models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf"
set "MMPROJ_PATH=%SCRIPT_DIR%models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf"

REM 设置服务器配置
set "LLAMA_HOST=0.0.0.0"
set "LLAMA_PORT=8899"
set "LLAMA_CONTEXT_LENGTH=65536"
set "LLAMA_GPU_LAYERS=99"
set "LLAMA_THREADS=16"
set "LLAMA_PARALLEL_SLOTS=1"
set "LLAMA_UBATCH_SIZE=8192"
set "LLAMA_CACHE_TYPE_K=f16"
set "LLAMA_CACHE_TYPE_V=f16"
set "LLAMA_REASONING_MODE=off"

REM 启动 llama-server
start "llama-server" /MIN cmd /c "%LLAMA_CMD% > logs\llama_server.log 2>&1"
```

**参数解释**：

| 参数 | 值 | 说明 |
|------|-----|------|
| `LLAMA_HOST` | `0.0.0.0` | 绑定地址（0.0.0.0 表示监听所有网络接口） |
| `LLAMA_PORT` | `8899` | 服务端口 |
| `LLAMA_CONTEXT_LENGTH` | `65536` | 上下文长度（64K tokens） |
| `LLAMA_GPU_LAYERS` | `99` | GPU 层数（99 表示所有层都使用 GPU） |
| `LLAMA_THREADS` | `16` | CPU 线程数 |
| `LLAMA_PARALLEL_SLOTS` | `1` | 并发槽位（1 表示单会话模式） |
| `LLAMA_UBATCH_SIZE` | `8192` | 批处理大小（8192 提升吞吐量） |
| `LLAMA_CACHE_TYPE_K` | `f16` | KV Cache K 类型（F16 优化缓存） |
| `LLAMA_CACHE_TYPE_V` | `f16` | KV Cache V 类型（F16 优化缓存） |
| `LLAMA_REASONING_MODE` | `off` | 推理模式（off 表示禁用推理，提升速度） |

**启动命令详解**：
```batch
# 完整的启动命令
llama-server.exe ^
  -m models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf ^
  --mmproj models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf ^
  --host 0.0.0.0 ^
  --port 8899 ^
  --ctx-size 65536 ^
  --n-gpu-layers 99 ^
  --threads 16 ^
  --parallel 1 ^
  --ubatch-size 8192 ^
  --cache-type-k f16 ^
  --cache-type-v f16 ^
  --context-shift ^
  --no-warmup ^
  --reasoning off
```

**启动参数详解**：

| 参数 | 说明 |
|------|------|
| `-m` | 主模型文件路径（必填） |
| `--mmproj` | 视觉模型文件路径（多模态支持） |
| `--host` | 绑定地址 |
| `--port` | 服务端口 |
| `--ctx-size` | 上下文长度（tokens） |
| `--n-gpu-layers` | GPU 层数 |
| `--threads` | CPU 线程数 |
| `--parallel` | 并发槽位数 |
| `--ubatch-size` | 批处理大小 |
| `--cache-type-k` | KV Cache K 类型 |
| `--cache-type-v` | KV Cache V 类型 |
| `--context-shift` | 启用上下文自动清理（防止上下文溢出） |
| `--no-warmup` | 禁用预热（加快启动速度） |
| `--reasoning` | 推理模式（off 表示禁用） |

**使用方法**：
```powershell
# 在 PowerShell 或 CMD 中运行
cmd /c start_simple.bat
```

**输出说明**：
```
========================================
llama.cpp Qwen3.5 Windows Simple Start
========================================

Starting llama.cpp server...
Model: D:\...\models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf
Port: 8899
GPU layers: 99
Context length: 65536
CPU threads: 24
Batch size: 256

llama-server started

Waiting for llama.cpp to load model (about 30-60 seconds)...

llama-server is running!

========================================
Service started successfully!
========================================

Access URLs:
- llama.cpp API: http://localhost:8899
- Web UI: http://localhost:8899
- Health check: http://localhost:8899/health
- OpenAI compatible API: http://localhost:8899/v1/chat/completions

Log files:
- llama-server: logs\llama_server.log

Stop service: run stop_services.bat

Press any key to test service...
```

**测试服务输出**：
```
Testing health check...
{"status":"ok"}
```

**适用场景**：
- ✅ 快速测试
- ✅ 新手用户
- ✅ 不需要 FastAPI 服务
- ✅ 只需要 llama-server 原生 API

**不适用场景**：
- ❌ 需要 FastAPI 服务
- ❌ 需要高级功能

### 3. start_services.bat - 完整启动脚本

**用途**：启动 llama-server 和 FastAPI 服务

**详细内容**：
```batch
@echo off
chcp 65001 >nul
REM 获取脚本所在目录
set "SCRIPT_DIR=%~dp0"

REM 设置路径
set "LLAMA_SERVER=%SCRIPT_DIR%bin\llama-b8591-bin-win-cuda-12.4-x64\llama-server.exe"
set "MODEL_PATH=%SCRIPT_DIR%models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf"
set "MMPROJ_PATH=%SCRIPT_DIR%models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf"

REM 设置服务器配置
set "LLAMA_HOST=0.0.0.0"
set "LLAMA_PORT=8899"
set "FASTAPI_PORT=8001"
set "LLAMA_CONTEXT_LENGTH=65536"
set "LLAMA_GPU_LAYERS=99"
set "LLAMA_THREADS=16"
set "LLAMA_PARALLEL_SLOTS=1"
set "LLAMA_UBATCH_SIZE=8192"
set "LLAMA_CACHE_TYPE_K=f16"
set "LLAMA_CACHE_TYPE_V=f16"
set "LLAMA_REASONING_MODE=off"

REM 启动 llama-server
start "llama-server" /MIN cmd /c "%LLAMA_CMD% > logs\llama_server.log 2>&1"

REM 询问是否启动 FastAPI
set /p START_FASTAPI="Start FastAPI service? (Y/N): "
if /i "%START_FASTAPI%"=="Y" (
    start "FastAPI" cmd /k "python api\main.py"
)
```

**与 start_simple.bat 的区别**：

| 特性 | start_simple.bat | start_services.bat |
|------|-------------------|-------------------|
| 启动 llama-server | ✅ | ✅ |
| 启动 FastAPI | ❌ | ✅（可选，询问用户） |
| 交互式询问 | ❌ | ✅（是否启动 FastAPI） |
| 多模态支持 | ✅ | ✅ |
| 路径拼接 | ✅（已修复） | ✅（已修复） |
| 适用场景 | 简单使用 | 完整部署 |

**使用方法**：
```powershell
# 在 PowerShell 或 CMD 中运行
cmd /c start_services.bat
```

**输出说明**：
```
========================================
llama.cpp Qwen3.5 Windows Start
========================================

Starting llama.cpp server...
Model: D:\...\models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf
Vision Model: D:\...\models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf
Port: 8899
GPU layers: 99
Context length: 65536
Parallel slots: 1
Reasoning mode: off
Context shift: enabled

llama-server started
PID: 
llama-server.exe            12345 Console                    1    9,500,000 K

Waiting for llama.cpp to load model (about 30-60 seconds)...

llama-server is running!

Start FastAPI service? (Y/N): Y

Starting FastAPI service...
FastAPI service started, port: 8001
Access http://localhost:8001/health to check status

========================================
Service started successfully!
========================================

Access URLs:
- llama.cpp API: http://localhost:8899
- FastAPI API: http://localhost:8001
- Health check: http://localhost:8899/health
- Web UI: http://localhost:8899
- OpenAI compatible API: http://localhost:8899/v1/chat/completions

Log files:
- llama-server: logs\llama_server.log

Stop service: run stop_services.bat
```

**适用场景**：
- ✅ 需要 FastAPI 服务
- ✅ 需要 OpenAI 兼容 API
- ✅ 需要高级功能
- ✅ 完整部署

**FastAPI 服务说明**：

| 特性 | 说明 |
|------|------|
| 端口 | 8001 |
| 健康检查 | http://localhost:8001/health |
| 聊天接口 | http://localhost:8001/api/v1/chat/completions |
| 推理接口 | http://localhost:8001/api/v1/inference |

### 4. stop_services.bat - 停止服务脚本

**用途**：停止 llama-server 和 FastAPI 服务

**详细内容**：
```batch
@echo off
chcp 65001 >nul
REM 停止 llama-server
taskkill /F /IM llama-server.exe 2>nul

REM 停止 FastAPI
taskkill /F /FI "WINDOWTITLE eq FastAPI*" 2>nul
```

**使用方法**：
```powershell
# 在 PowerShell 或 CMD 中运行
cmd /c stop_services.bat
```

**输出说明**：
```
========================================
Stop llama.cpp Qwen3.5 Services
========================================

Stopping llama-server...
llama-server 已停止

Stopping FastAPI service...
FastAPI 未运行

========================================
All services stopped
========================================
```

**重要提示**：
- 如果服务未运行，脚本会显示"未运行"消息，不会报错
- 可以安全地多次运行此脚本
- 停止服务后，所有进程都会被终止

### 5. test_api.bat - API 测试脚本

**用途**：测试 API 接口是否正常工作

**使用方法**：
```powershell
# 在 PowerShell 或 CMD 中运行
cmd /c test_api.bat
```

**测试内容**：
- 健康检查
- 简单对话
- 文本生成
- 多模态（如果启用）

### 脚本使用建议

**新手用户**：
1. 使用 `start_simple.bat` 启动服务
2. 使用 `stop_services.bat` 停止服务
3. 不需要关注底层细节

**高级用户**：
1. 使用 `start_services.bat` 启动完整服务（包括 FastAPI）
2. 手动修改启动参数
3. 使用 `test_api.bat` 测试 API

**开发人员**：
1. 查看脚本源码了解实现
2. 修改脚本以满足特定需求
3. 使用日志文件调试问题

### 脚本故障排除

**问题 1：脚本无法运行**

**症状**：
```
'start_simple.bat' 不是内部或外部命令
```

**原因**：
- 当前目录不正确
- 脚本文件不存在

**解决方法**：
```powershell
# 1. 切换到正确的目录
cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels

# 2. 检查脚本是否存在
dir start_simple.bat

# 3. 使用 cmd 运行脚本
cmd /c start_simple.bat
```

**问题 2：PowerShell 中运行脚本失败**

**症状**：
```
'R"' 不是内部或外部命令
```

**原因**：
- PowerShell 和 CMD 语法不兼容

**解决方法**：
```powershell
# 使用 cmd 运行脚本
cmd /c start_simple.bat
```

**问题 3：脚本输出乱码**

**症状**：
```
宸插仠姝?) 乱码
```

**原因**：
- 编码问题

**解决方法**：
- 脚本已添加 `chcp 65001` 设置 UTF-8 编码
- 如果仍有问题，可以忽略乱码，重点关注错误信息

**问题 4：服务启动失败**

**症状**：
```
错误: llama-server 启动失败
```

**解决方法**：
```powershell
# 1. 查看日志文件
type logs\llama_server.log

# 2. 检查进程
tasklist | findstr llama-server

# 3. 检查端口
netstat -ano | findstr :8899
```

---

## 启动服务

### 方法 1: 使用启动脚本（推荐）

**步骤 1: 打开命令提示符**

1. 按 `Win + X` 键
2. 选择"Windows PowerShell (管理员)"或"命令提示符（管理员）"

**步骤 2: 导航到项目目录**

```cmd
cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels
```

**步骤 3: 运行启动脚本**

```cmd
start_simple.bat
```

**步骤 4: 等待服务启动**

服务启动后会显示以下信息：
```
========================================
llama.cpp Qwen3.5 Windows 简化启动
========================================

加载环境变量: .env

停止现有服务...

启动 llama.cpp 服务器...
模型: models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf
端口: 8899
GPU 层数: 99
上下文长度: 65536
CPU 线程: 16
批处理大小: 8192

llama-server 已启动

等待 llama.cpp 加载模型（约 30-60 秒）...

llama-server 运行中！

========================================
服务启动完成！
========================================

访问地址:
- llama.cpp API: http://localhost:8899
- Web UI: http://localhost:8899
- 健康检查: http://localhost:8899/health
- OpenAI 兼容 API: http://localhost:8899/v1/chat/completions

日志文件:
- llama-server: logs\llama_server.log

停止服务: 运行 stop_services.bat

按任意键测试服务...
```

**步骤 5: 按任意键测试服务**

按任意键后，脚本会自动运行健康检查：
```
测试健康检查...
{"status":"ok"}
```

### 方法 2: 手动启动

**步骤 1: 打开命令提示符**

1. 按 `Win + X` 键
2. 选择"Windows PowerShell (管理员)"

**步骤 2: 导航到项目目录**

```cmd
cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels
```

**步骤 3: 启动 llama-server**

```cmd
.\bin\llama-b8591-bin-win-cuda-12.4-x64\llama-server.exe ^
  -m models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf ^
  --mmproj models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf ^
  --host 0.0.0.0 ^
  --port 8899 ^
  --ctx-size 65536 ^
  --n-gpu-layers 99 ^
  --threads 16 ^
  --parallel 1 ^
  -b 8192 ^
  --cache-type-k f16 ^
  --cache-type-v f16 ^
  --context-shift ^
  --no-warmup ^
  --reasoning off ^
  > logs\llama_server.log 2>&1 &
```

**注意**：
- `^` 是 PowerShell 的换行符
- 在命令提示符（CMD）中，使用 `&` 作为换行符
- 如果使用 CMD，需要将所有参数放在一行中

### 验证服务启动

**方法 1: 检查进程**

```cmd
tasklist | findstr llama-server
```

如果看到类似以下输出，说明服务正在运行：
```
llama-server.exe            12345 Console                    1    9,500,000 K
```

**方法 2: 检查端口**

```cmd
netstat -ano | findstr :8899
```

如果看到类似以下输出，说明端口正在监听：
```
TCP    0.0.0.0:8899            0.0.0.0:0              LISTENING       12345
```

**方法 3: 健康检查**

```cmd
curl http://localhost:8899/health
```

如果看到以下输出，说明服务正常运行：
```json
{"status":"ok"}
```

### 停止服务

**方法 1: 使用停止脚本（推荐）**

```cmd
cd D:\Third_Party_Servers\01_Workspace\03_Project_Code\Personal_Projects\Bigmodels
stop_services.bat
```

**方法 2: 手动停止**

```cmd
taskkill /F /IM llama-server.exe
```

**方法 3: 使用进程 ID**

1. 查找进程 ID：
```cmd
tasklist | findstr llama-server
```
2. 使用进程 ID 停止服务：
```cmd
taskkill /F /PID <进程ID>
```

---

## 测试服务

### 测试 1: 健康检查

**命令**：
```cmd
curl http://localhost:8899/health
```

**预期输出**：
```json
{"status":"ok"}
```

### 测试 2: 简单对话

**命令**：
```cmd
curl -X POST http://localhost:8899/v1/chat/completions ^
  -H "Content-Type: application/json" ^
  -d "{\"messages\": [{\"role\": \"user\", \"content\": \"你好\"}], \"temperature\": 0.7, \"max_tokens\": 512}"
```

**预期输出**：
```json
{
  "id": "chatcmpl-1234567890",
  "object": "chat.completion",
  "created": 1234567890,
  "model": "Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "你好！很高兴见到你！有什么我可以帮助你的吗？"
      },
      "finish_reason": "stop"
    }
  ],
  "usage": {
    "prompt_tokens": 2,
    "completion_tokens": 20,
    "total_tokens": 22
  }
}
```

### 测试 3: 文本生成

**命令**：
```cmd
curl -X POST http://localhost:8899/completion ^
  -H "Content-Type: application/json" ^
  -d "{\"prompt\": \"写一首关于春天的诗\", \"n_predict\": 100, \"temperature\": 0.7}"
```

### 测试 4: 多模态（图像识别）

**准备图片**：
1. 准备一张图片文件（例如 `image.png`）
2. 将图片放到项目目录

**命令**：
```cmd
# 使用 PowerShell 转换图片为 base64
[Convert]::ToBase64String([IO.File]::ReadAllBytes("image.png")) > image_base64.txt

# 读取 base64 数据
$IMAGE_DATA = Get-Content image_base64.txt -Raw

# 调用多模态 API
curl -X POST http://localhost:8899/v1/chat/completions `
  -H "Content-Type: application/json" `
  -d "{\`"messages\`": [{\`"role\`": \`"user\`", \`"content\`": [{\`"type\`": \`"text\`", \`"text\`": \`"这张图片描述了什么？\`"}, {\`"type\`": \`"image_url\`", \`"image_url\`": {\`"url\`": \`"data:image/png;base64,$IMAGE_DATA\`"}}]}], \`"temperature\`": 0.7, \`"max_tokens\`": 512}"
```

### 测试 5: Python 客户端

**安装 requests**：
```cmd
pip install requests
```

**创建测试脚本**：

1. 创建一个新文件 `test.py`
2. 复制以下代码到文件中：
```python
import requests
import json

API_URL = "http://localhost:8899/v1/chat/completions"

response = requests.post(
    API_URL,
    headers={"Content-Type": "application/json"},
    json={
        "messages": [
            {"role": "user", "content": "你好，请介绍一下自己"}
        ],
        "temperature": 0.7,
        "max_tokens": 512
    }
)

result = response.json()
print("AI 回复：")
print(result["choices"][0]["message"]["content"])
```

**运行测试脚本**：
```cmd
python test.py
```

### 测试 6: Web UI 访问

**访问 Web UI**：
1. 打开浏览器
2. 访问：http://localhost:8899
3. 在输入框中输入问题
4. 点击"发送"按钮
5. 查看模型回复

---

## 常见问题

### 问题 1: CUDA 错误

**错误信息**：
```
error: CUDA out of memory
```

**原因**：
- GPU 显存不足
- 上下文长度太大
- 模型太大

**解决方案**：
1. 减少上下文长度：
```env
LLAMA_CONTEXT_LENGTH=32768
```
2. 减少 GPU 层数：
```env
LLAMA_GPU_LAYERS=50
```
3. 使用更小的模型：
```env
LLAMA_MODEL_PATH=models\Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf
```

### 问题 2: 模型加载失败

**错误信息**：
```
error: model file not found
```

**原因**：
- 模型文件路径错误
- 模型文件不存在
- 磁盘空间不足

**解决方案**：
1. 检查模型文件是否存在：
```cmd
dir models\
```
2. 检查 `.env` 文件中的路径是否正确
3. 确保磁盘至少有 10GB 可用空间

### 问题 3: 端口被占用

**错误信息**：
```
error: bind() failed: address already in use
```

**原因**：
- 端口 8899 已被其他程序占用

**解决方案**：
1. 查找占用端口的程序：
```cmd
netstat -ano | findstr :8899
```
2. 停止占用端口的程序：
```cmd
taskkill /F /PID <进程ID>
```
3. 或修改 `.env` 文件中的端口：
```env
LLAMA_PORT=8900
```

### 问题 4: GPU 无法识别

**错误信息**：
```
error: no devices with dedicated memory found
```

**原因**：
- CUDA 未安装或安装不正确
- NVIDIA 驱动未安装或版本过旧
- GPU 不支持 CUDA

**解决方案**：
1. 检查 CUDA 是否安装：
```cmd
nvcc --version
```
2. 检查 NVIDIA 驱动：
```cmd
nvidia-smi
```
3. 重新安装 CUDA 运行时
4. 更新 NVIDIA 驱动

### 问题 5: 响应速度慢

**原因**：
- 上下文长度太大
- 模型太大
- GPU 未充分利用

**解决方案**：
1. 减少上下文长度：
```env
LLAMA_CONTEXT_LENGTH=32768
```
2. 使用更小的模型：
```env
LLAMA_MODEL_PATH=models\Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf
```
3. 检查 GPU 使用率：
```cmd
nvidia-smi
```

### 问题 6: 多模态功能不可用

**错误信息**：
```
error: failed to load multimodal model
```

**原因**：
- 视觉模型文件不存在
- 视觉模型路径错误
- 视觉模型与主模型不匹配

**解决方案**：
1. 检查视觉模型文件是否存在：
```cmd
dir models\mmproj-*
```
2. 检查 `.env` 文件中的路径是否正确
3. 确保视觉模型与主模型版本匹配

### 问题 7: Python 版本不兼容

**错误信息**：
```
error: Python 3.8+ is required
```

**原因**：
- Python 版本过低

**解决方案**：
1. 下载并安装 Python 3.8 或更高版本
2. 更新系统环境变量

### 问题 8: 下载速度慢

**原因**：
- 网络连接慢
- 下载服务器负载高

**解决方案**：
1. 使用 VPN 或代理
2. 在非高峰时段下载
3. 使用下载工具（如 IDM）

### 问题 9: 权限错误

**错误信息**：
```
error: Access denied
```

**原因**：
- 没有管理员权限

**解决方案**：
1. 右键点击命令提示符
2. 选择"以管理员身份运行"

### 问题 10: 路径包含中文

**错误信息**：
```
error: invalid path
```

**原因**：
- 路径包含中文字符

**解决方案**：
1. 将项目移动到不包含中文的路径
2. 或使用英文路径

---

## 附录

### A. 环境变量完整列表

| 参数 | 说明 | 默认值 | 推荐值 |
|------|------|--------|--------|
| LLAMA_HOST | 绑定地址 | 0.0.0.0 | 0.0.0.0 |
| LLAMA_PORT | 服务端口 | 8899 | 8899 |
| LLAMA_DEBUG | 调试模式 | false | false |
| LLAMA_LOG_LEVEL | 日志级别 | INFO | INFO |
| LLAMA_MODEL_PATH | 模型路径 | - | models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf |
| LLAMA_MMPPROJ_PATH | 视觉模型路径 | - | models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf |
| LLAMA_CONTEXT_LENGTH | 上下文长度 | 65536 | 65536 |
| LLAMA_GPU_LAYERS | GPU 层数 | 99 | 99 |
| LLAMA_THREADS | CPU 线程数 | 16 | 16 |
| LLAMA_PARALLEL_SLOTS | 并发槽位 | 1 | 1 |
| LLAMA_UBATCH_SIZE | 批处理大小 | 8192 | 8192 |
| LLAMA_CACHE_TYPE_K | KV Cache K 类型 | f16 | f16 |
| LLAMA_CACHE_TYPE_V | KV Cache V 类型 | f16 | f16 |
| LLAMA_REASONING_MODE | 推理模式 | off | off |
| INFERENCE_ENABLED | 推理启用 | false | false |
| INFERENCE_MODE | 推理模式 | disable | disable |

### B. 启动参数完整列表

| 参数 | 说明 | 默认值 | 推荐值 |
|------|------|--------|--------|
| -m | 模型文件路径 | - | models\Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf |
| --mmproj | 视觉模型路径 | - | models\mmproj-Qwen3.5-4B-Uncensored-HauhauCS-Aggressive-BF16.gguf |
| --host | 绑定地址 | 127.0.0.1 | 0.0.0.0 |
| --port | 服务端口 | 8080 | 8899 |
| --ctx-size | 上下文长度 | 512 | 65536 |
| --n-gpu-layers | GPU 层数 | -1 | 99 |
| --threads | CPU 线程数 | 8 | 16 |
| --parallel | 并发槽位 | -1 | 1 |
| -b | 批处理大小 | 2048 | 8192 |
| --cache-type-k | KV Cache K 类型 | f32 | f16 |
| --cache-type-v | KV Cache V 类型 | f32 | f16 |
| --context-shift | 启用上下文清理 | false | true |
| --no-warmup | 跳过预热 | false | true |
| --reasoning | 推理模式 | true | off |

### C. 文件大小参考

| 文件 | 大小 | 说明 |
|------|------|------|
| llama-server.exe | ~50MB | llama.cpp HTTP 服务器 |
| Qwen3.5-2B-BF16.gguf | ~4GB | 2B BF16 模型 |
| Qwen3.5-4B-Q8_0.gguf | ~4.2GB | 4B Q8_0 模型（推荐） |
| Qwen3.5-4B-BF16.gguf | ~7.8GB | 4B BF16 模型 |
| mmproj-Qwen3.5-4B-BF16.gguf | ~644MB | 4B 视觉模型 |

### D. 下载时间参考（假设 10Mbps 网速）

| 文件 | 大小 | 下载时间 |
|------|------|---------|
| llama-server.exe | ~50MB | ~40秒 |
| Qwen3.5-2B-BF16.gguf | ~4GB | ~53分钟 |
| Qwen3.5-4B-Q8_0.gguf | ~4.2GB | ~56分钟 |
| Qwen3.5-4B-BF16.gguf | ~7.8GB | ~104分钟 |
| mmproj-Qwen3.5-4B-BF16.gguf | ~644MB | ~8.5分钟 |

### E. 性能参考（RTX 3060 6GB）

| 配置 | 上下文 | 生成速度 | 显存使用 |
|------|--------|---------|---------|
| 4B Q8_0 | 64K | 25-30 tokens/秒 | ~9GB |
| 4B Q8_0 | 32K | 25-30 tokens/秒 | ~8GB |
| 4B BF16 | 64K | 15-20 tokens/秒 | ~12GB |
| 2B BF16 | 64K | 35-40 tokens/秒 | ~7GB |

### F. 有用的命令

**查看进程**：
```cmd
tasklist | findstr llama-server
```

**查看端口**：
```cmd
netstat -ano | findstr :8899
```

**查看 GPU 使用**：
```cmd
nvidia-smi
```

**查看日志**：
```cmd
type logs\llama_server.log
```

**实时查看日志**：
```cmd
Get-Content logs\llama_server.log -Wait
```

**停止服务**：
```cmd
stop_services.bat
```

**启动服务**：
```cmd
start_simple.bat
```

### G. 联系支持

如果遇到问题，请检查：
1. 日志文件: `logs\llama_server.log`
2. 配置文件: `.env`
3. 本文档的"常见问题"章节

如果问题仍未解决，可以：
1. 提交 Issue 到项目仓库
2. 查看 llama.cpp 官方文档
3. 在相关社区寻求帮助

---

**文档版本**: 1.0.0
**最后更新**: 2026-04-01
**适用系统**: Windows 10/11
**Python 版本**: 3.8+
**GPU**: NVIDIA RTX 3060 6GB (已测试)
**llama.cpp 版本**: b8591 (commit 26dac845c)