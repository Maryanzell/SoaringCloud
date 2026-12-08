# 升云中国官网 · 静态站（GitHub Pages + Supabase 账号）

一个纯前端单页站：`index.html` 里 CSS / JS 全部内联，图片在 `assets/`，账号系统用 Supabase（邮箱注册登录）。

## 目录

```
soaring-cloud-site/
├── index.html            网站在这里（唯一要改配置的文件）
├── assets/               站内所有图片（含你提供的城市图）
├── supabase-schema.sql   账号表、权限、注册自动建档
├── README.md             本文件
└── .nojekyll             让 GitHub Pages 按原样输出静态文件
```

## 一、在 Supabase 建库（约 3 分钟）

1. 打开 [supabase.com](https://supabase.com) 注册，**New project**，区域选 Singapore 或 Tokyo，设置数据库密码（记下来，后面用不到但别丢）。
2. 左侧 **SQL Editor → New query**，把 `supabase-schema.sql` 全文粘贴进去，点 **Run**。执行成功会建好 `profiles` 表和「注册即建档」触发器。
3. 左侧 **Project Settings → API**，复制这两个值：
   - `Project URL`，形如 `https://abcdefghijkl.supabase.co`
   - `anon public` 这个 key（很长的一串 `eyJ...`）
4. **Authentication → Sign In / Providers → Email**：
   - 想立刻能登录：把 **Confirm email** 关掉（关闭后注册即可登录，适合内测）。
   - 想验证邮箱：保持开启，注册后去邮箱点确认链接。
5. **Authentication → URL Configuration**：`Site URL` 填你之后的线上地址 `https://你的用户名.github.io/仓库名/`，`Redirect URLs` 也加一条同样的地址（用于「重设密码」邮件跳回）。

## 二、填入配置

用编辑器打开 `index.html`，搜索 `SUPABASE_URL`，只改这两行：

```js
const SUPABASE_URL = 'https://abcdefghijkl.supabase.co';
const SUPABASE_ANON_KEY = 'eyJhbGciOi...';
```

> `anon` key 是设计给浏览器用的公开密钥，可以放在前端；**绝对不要**把 `service_role` key 写进网页。

## 三、上传到 GitHub 并开启 Pages

**网页方式（最省事）**

1. 新建仓库（Public 或 Private 都行，Private 的 Pages 需要付费账号；用 Public 即可）。
2. **Add file → Upload files**，把 `index.html`、`assets` 文件夹、`supabase-schema.sql`、`README.md`、`.nojekyll` 一起拖进去 → Commit。
3. 仓库 **Settings → Pages** → Source 选 **Deploy from a branch** → Branch 选 `main`、目录选 `/(root)` → Save。
4. 等 1 分钟左右，页面顶部出现 `https://你的用户名.github.io/仓库名/` 就是上线了。之后改内容只需重新上传 `index.html`。

**命令行方式**

```bash
cd soaring-cloud-site
git init
git add .
git commit -m "init: 升云中国官网"
git branch -M main
git remote add origin https://github.com/你的用户名/仓库名.git
git push -u origin main
```

（Windows 上传含 `.nojekyll` 这种点开头的文件时，文件管理器可能隐藏它；用 `git add .` 提交能带上。）

## 四、账号规则

- 注册后 `profiles` 表自动写入一条记录：`level = 0`（烟岚卡）、`points = 0`。
- 会员等级四档：0 烟岚卡 `MIST` / 1 霓虹卡 `IRIS`（成长值 500）/ 2 彩霞卡 `RAINBOW`（2000）/ 3 云端卡 `CLOUD`（6000）。
- 前端只能改昵称；等级和彩云点请用后台（`service_role` 或 SQL Editor）写入，防止用户在浏览器里自改积分。
- 自测时想看到等级和积分的变化：SQL Editor 里执行

```sql
update public.profiles set points = 820, level = 2 where email = '你的邮箱@example.com';
```

## 五、验收清单

1. 打开站点 → 首页正常，导航三板块、三张入口卡背景图都在。
2. 页脚「云际虹彩汇」蓝色按钮 → 会员页开屏动画（深蓝底、白色徽标 + SOARING COLOURY 字标）。
3. 会员 → 账号页 → 右上「登录 / 注册」→ 切到「注册」→ 填邮箱密码 → 注册成功。
4. 登录后账号页顶部显示邮箱，下面显示「会员等级 / 彩云点」，四个入口可点开：会员等级、彩云点、帮助、设置。
5. 设置 → 退出登录，回到未登录状态。

## 六、常见问题

| 现象 | 原因与处理 |
| --- | --- |
| 注册后没收到邮件 | 邮件可能进垃圾箱；或直接在 Supabase 关闭 Confirm email 走免验证流程 |
| 登录提示 Invalid login credentials | 密码不对，或邮箱还没确认 |
| 页面白屏 / 样式全丢 | `index.html` 必须和 `assets` 同级放在仓库根目录 |
| 账号页一直显示「-」 | 没登录，或 RLS 策略没执行成功（重跑 schema 的 policy 部分） |
| 打开站点 404 | Pages 还没构建完，或分支/目录选错（应为 main + /(root)） |
| 重设密码邮件点开报错 | `Authentication → URL Configuration` 的 Redirect URLs 没加线上地址 |

## 七、说明

- 图片全部本地化放在 `assets/`，不依赖任何外链图床，克隆下来直接能跑。
- 字体走 `miaoda.feishu.cn` 的自托管 Noto Serif SC；断网时回退到系统宋体，版式不受影响。
- 开屏动画与页面滚动都只用 `transform` / `opacity`，手机端不掉帧。
