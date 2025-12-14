# GLM-ASR

基于 FastAPI 的语音转文字服务，使用 GLM-ASR-Nano 模型。提供 OpenAI 兼容的 API 接口。

架构设计灵感来自 [faster-whisper-server](https://github.com/fedirz/faster-whisper-server)。

## 特性

- **OpenAI 兼容 API**：可直接替换 OpenAI 的音频转写接口
- **智能音频切分**：基于静音检测的智能切分，不会在说话中间截断
- **多格式支持**：通过 FFmpeg 支持各种音频格式
- **GPU 加速**：支持 CUDA 加速推理
- **多线程推理**：异步处理，支持并发请求
- **多 GPU 支持**：通过 docker-compose 实现多 GPU 负载均衡
- **Docker 支持**：生产环境就绪的容器化部署

## 环境要求

- Python 3.10+
- CUDA 12.1（GPU 加速需要）
- FFmpeg

## 安装

### 本地安装

1. 克隆仓库：
```bash
git clone https://github.com/lsj5031/glm-asr-docker.git
cd glm-asr-docker
```

2. 创建虚拟环境：
```bash
python -m venv .venv
source .venv/bin/activate  # Windows: .venv\Scripts\activate
```

3. 安装依赖：
```bash
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121
pip install -r requirements.txt
```

4. 启动服务：
```bash
python server.py
```

服务地址：`http://localhost:8000`

### Docker 部署

#### 单 GPU 部署

```bash
# 构建镜像
docker build -t glm-asr .

# 运行容器
docker run --gpus all -p 8000:8000 \
  -v ~/.cache/huggingface:/home/appuser/.cache/huggingface \
  glm-asr
```

#### 多 GPU 部署（推荐）

使用 docker-compose 实现双 GPU 负载均衡：

```bash
# 启动服务
docker compose up -d --build

# 查看日志
docker compose logs -f

# 停止服务
docker compose down
```

架构：
```
客户端 ──► :8000 (Nginx) ──┬──► asr-gpu0 (GPU 0)
                          └──► asr-gpu1 (GPU 1)
```

#### 跨平台构建

在 ARM 机器上构建 x86 镜像：

```bash
./build.sh

# 自定义镜像名
IMAGE_NAME=myregistry/glm-asr IMAGE_TAG=v1.0 ./build.sh
```

## 配置

通过环境变量配置服务，参考 `.env.example`：

| 变量 | 默认值 | 说明 |
|------|--------|------|
| `MODEL_ID` | `zai-org/GLM-ASR-Nano-2512` | HuggingFace 模型 ID |
| `SILENCE_DB_THRESH` | `-35dB` | 静音检测阈值（越小越灵敏） |
| `SILENCE_MIN_DURATION` | `0.4` | 最小静音时长（秒） |
| `MAX_SEGMENT_LEN` | `25.0` | 最大音频片段长度（秒） |
| `INFERENCE_WORKERS` | `2` | 推理线程数 |

## API 使用

### 音频转写

```bash
curl -X POST "http://localhost:8000/v1/audio/transcriptions" \
  -H "Content-Type: multipart/form-data" \
  -F "file=@audio.mp3"
```

响应：
```json
{
  "text": "转写的文本内容..."
}
```

### 获取模型列表

```bash
curl "http://localhost:8000/v1/models"
```

响应：
```json
{
  "data": [
    {
      "id": "glm-nano-2512",
      "object": "model"
    }
  ]
}
```

### API 文档

服务运行后访问 `http://localhost:8000/docs` 查看交互式 API 文档。

## 音频处理流程

```
音频上传 ──► 格式转换 ──► 静音检测 ──► 智能切分 ──► 模型推理 ──► 合并结果
                         (FFmpeg)    (贪婪算法)   (多线程)
```

- **智能切分**：在静音点切分音频，保持句子完整性
- **贪婪合并**：尽量延长每个片段，减少切分次数
- **异步推理**：推理不阻塞 I/O，支持并发请求

## 前端应用

以下前端应用兼容本服务的 OpenAI 风格 API：

- **[NeuralWhisper](https://github.com/lsj5031/NeuralWhisper)** - 现代化的 Web 语音转写前端
- **[WhisperSqueak](https://github.com/lsj5031/WhisperSqueak)** - 轻量级桌面转写应用

## 模型

使用 [ZAI 组织](https://huggingface.co/zai-org) 的 [GLM-ASR-Nano-2512](https://huggingface.co/zai-org/GLM-ASR-Nano-2512) 模型，具有高效的语音识别能力和较低的计算开销。

## 性能说明

- 音频自动重采样至 16kHz
- 基于静音检测智能切分（默认最大 25 秒）
- 使用 bfloat16 精度推理
- 支持多线程并发处理

## 致谢

- **GLM-ASR** - ZAI 组织的语音识别模型 ([zai-org/GLM-ASR-Nano-2512](https://huggingface.co/zai-org/GLM-ASR-Nano-2512))
- **faster-whisper-server** - [Fedir Zadniprovskyi](https://github.com/fedirz/faster-whisper-server) 的架构设计
- **FastAPI** - Python Web 框架
- **HuggingFace** - Transformers 库和模型托管

## 许可证

MIT License

## 贡献

欢迎提交 Pull Request。特别欢迎以下方面的改进：
- Dockerfile 优化（更小的镜像、更好的缓存）
- 性能优化
- 新功能建议

## 引用

如果在研究中使用本项目，请引用原始 GLM-ASR 模型：

```bibtex
@misc{glm-asr,
  title={GLM-ASR: Global Large-scale Multimodal Model for Automatic Speech Recognition},
  author={ZAI Organization},
  year={2024},
  url={https://huggingface.co/zai-org}
}
```
