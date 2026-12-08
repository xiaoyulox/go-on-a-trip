# 吉林市文旅 · go on a trip

吉林市文旅 Web Demo：景点地图 + 地标打卡 + 攻略评价 + 照片墙 + AI 导游与路线规划。
视觉是柔和马卡龙插画风（大圆角、浅色软阴影、矢量插画、Lottie 素材），主题跟随真实时间自动切换白天 / 黄昏 / 夜晚。

## 技术栈

| 层 | 选型 |
| --- | --- |
| 前端 | Flutter Web（`flutter_map`、`lottie`、`geolocator`、`http`） |
| 后端 | Go 1.26 + Gin |
| 数据库 | MySQL 8（仅评价、打卡两张表） |
| 第三方 | 天翼星辰 Xing4.1-Preview（AI 问答 / 路线 / 海报文案）、和风天气（实时天气） |
| 地图瓦片 | `tile.openstreetmap.de`，前端叠加淡色滤镜压成马卡龙色调 |

## 目录结构

```
backend/                 Gin 服务
  internal/handler/      places / review / checkin / ai / weather
  internal/model/        Attraction、Review、Checkin
  internal/db/           连接 MySQL 并自动建表
frontend/                Flutter Web
  lib/pages/             map / checkin / reviews / profile / route / ai_chat / poster
  lib/theme/             TripPalette、时段主题、全局 ThemeData
  lib/widgets/           插画、Lottie、情绪表盘、天空背景、软阴影组件
  assets/lottie/         星、月、云、小屋四个矢量 Lottie
uploads/                 打卡照片（运行时生成，已 gitignore）
```

## 快速开始

### 1. 后端

```bash
cd backend
cp .env.example .env       # 填自己的 MySQL / AI / 天气配置
go run .                   # 监听 :8080
```

数据库需要先建好空库：

```sql
CREATE DATABASE jilin_trip DEFAULT CHARSET utf8mb4;
```

`reviews`、`checkins` 两张表由服务启动时自动创建；景点数据是代码内硬编码的（见 [places.go](backend/internal/handler/places.go)），不落库。

### 2. 前端

```bash
cd frontend
flutter pub get
flutter run -d chrome --web-port=8090
```

Web 端默认请求 `http://localhost:8080/api`（见 [api_service.dart](frontend/lib/services/api_service.dart)）。Android 模拟器走 `10.0.2.2`，真机需要改成局域网 IP。

## 环境变量

`backend/.env` 模板见 [backend/.env.example](backend/.env.example)，仓库不包含真实的 `.env`。

| 变量 | 说明 |
| --- | --- |
| `PORT` | 服务端口，默认 8080 |
| `STATIC_TOKEN` | 前端请求头 `X-Static-Token` 校验值，演示用占位鉴权 |
| `MYSQL_DSN` | MySQL DSN，需带 `parseTime=True&loc=Local` |
| `XING_BASE_URL` / `XING_API_KEY` / `XING_MODEL` | AI 导游、路线、海报文案所用的 OpenAI 兼容接口 |
| `QWEATHER_HOST` / `QWEATHER_KEY` | 和风天气；`QWEATHER_HOST` 留空时返回 mock 天气 |

## 功能

- **地图**：15 个景点，按 6 类区分 marker 图标（城市山林 / 人文古迹 / 雾凇观景 / 旅游度假 / 文博展馆 / 城市休闲），点击弹出详情
- **时段主题**：7–16 点白天、16–19 点黄昏、19–7 点星空；可用 `?phase=day|dusk|night` 强制切换，右上角胶囊也可手动切换（长按恢复跟随时钟）
- **地标打卡**：拍照上传 + 情绪表盘选心情 + 备注，照片存 `uploads/`
- **攻略评价**：按景点打分与留言，展示平均分
- **AI 导游 / 路线**：基于天翼星辰的问答与多日路线生成
- **照片墙 / 海报**：个人打卡汇总，AI 生成文案并排版成海报导出

## 字体说明

仓库**不包含** `frontend/assets/fonts/HiraginoSansGB.ttc`（22MB 苹果版权字体，不可分发）。
pubspec 里对应的 `fonts:` 段已注释，未注册 `CnFont` 时 Flutter 自动回退系统字体（macOS 的 PingFang SC、Android 的 Noto Sans CJK），构建和显示都不受影响。
想用回 Hiragino：把字体放到 `frontend/assets/fonts/`，并取消 [pubspec.yaml](frontend/pubspec.yaml) 中那段注释。

## 已知限制

- 鉴权是固定 token，仅作演示，未做用户体系
- 前端 API 地址写死 `localhost:8080`，部署时需要改为相对路径或环境变量
- 拍照上传存本地磁盘 `uploads/`，未接入对象存储
- 景点坐标为景点位置近似值，非测绘数据