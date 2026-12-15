local o = vim.o -- 读取或直接赋值选项
local opt = vim.opt -- 操作选项，支持 append/remove 等方法

o.virtualedit = "block" -- Ctrl-v 块选择时，允许光标进入行尾后的空白区域
o.wildignorecase = true -- 文件和目录补全忽略大小写；fileignorecase 已开启时无额外效果
o.swapfile = true -- 创建交换文件，便于崩溃后恢复未保存的内容

o.timeout = true -- 为组合快捷键映射启用等待超时
o.ttimeout = true -- 为终端发送的特殊按键编码启用等待超时
o.timeoutlen = 500 -- 组合快捷键的等待时间为 500ms，例如插入模式的 jk
o.ttimeoutlen = 50 -- 等待终端按键编码的时间为 50ms，兼顾响应速度和慢速连接下的识别
o.updatetime = 500 -- 停止输入 500ms 后可触发 CursorHold（当前用于诊断浮窗），也影响交换文件写入时机

o.ignorecase = true -- 搜索默认忽略大小写
o.smartcase = true -- 搜索词包含大写字母时区分大小写
o.inccommand = "split" -- 输入替换命令时实时预览结果，必要时打开预览分屏
o.cursorline = true -- 高亮光标所在行，颜色由主题的 CursorLine 高亮组控制
o.showmode = false -- 隐藏 -- INSERT -- 等模式提示，由状态栏显示模式

-- 追加消息选项，保留 LazyVim 已有的标记：
-- a：简写文件信息；o/O：允许部分文件读写和 quickfix 消息覆盖前面的消息
-- T：在中间截断过长的其他消息；I：隐藏启动欢迎信息
-- c：隐藏部分原生补全提示；F：隐藏打开或重新读取文件时的文件信息
opt.shortmess:append("aoOTIcF")

o.scrolloff = 5 -- 垂直滚动时，尽量在光标上下各保留 4 行
o.sidescrolloff = 5 -- 水平滚动时，尽量在光标左右各保留 5 列
o.ruler = false -- 隐藏内置行列位置提示，不影响状态栏自己显示位置
o.showcmd = false -- 隐藏未输入完整的普通模式命令和可视选择范围提示

-- 以下 pum 选项控制原生补全菜单，blink.cmp 自己绘制的菜单由插件配置控制
o.pumheight = 15 -- 原生补全菜单最多显示 15 行
o.pummaxwidth = 30 -- 原生补全菜单最大宽度为 30 列
o.pumborder = "rounded" -- 原生补全菜单使用圆角边框

o.list = true -- 显示 listchars 指定的空白字符和内容溢出标记
-- tab：Tab；nbsp：不可断空格；trail：行尾空格；extends/precedes：右侧/左侧还有内容
-- 如需显示行尾位置，可在字符串中追加 ,eol:¬
o.listchars = "tab:» ,nbsp:+,trail:·,extends:→,precedes:←"
o.fillchars = "trunc:…" -- 截断提示符使用省略号；直接赋值会替换已有的 fillchars 设置

o.foldmethod = "expr" -- 根据语法结构计算折叠范围，包含结束花括号
o.foldexpr = "v:lua.vim.treesitter.foldexpr()" -- 使用 Treesitter 折叠
o.foldtext = "v:lua.require'config.folding'.text()" -- 单行内容直接展示，多行显示省略号，并保留结束花括号
o.foldlevelstart = 99 -- 开始编辑文件时设置折叠层级为 99，通常让折叠默认展开
o.undofile = true -- 持久保存撤销历史，重新打开文件后仍可撤销
o.linebreak = true -- 开启 wrap 时，优先在单词间等合适位置进行屏幕折行
o.breakindent = true -- 开启 wrap 时，折行后的屏幕行保持原行缩进
o.smoothscroll = true -- 允许折行的长行按屏幕行滚动，不是滚动动画
o.expandtab = true -- 插入缩进时使用空格代替 Tab，不转换文件中已有的 Tab
o.tabstop = 2 -- 文件中实际 Tab 字符按 2 列宽显示
o.sw = 2 -- shiftwidth 的缩写，自动缩进和 >>/<< 等操作每次缩进 2 列
o.wrap = false -- 长行不进行屏幕折行，超出窗口的内容通过水平滚动查看
o.number = true -- 显示行号，不会关闭已有的相对行号设置
o.signcolumn = "yes" -- 始终保留诊断、Git 等标记使用的符号列，减少文本左右移动
o.textwidth = 0 -- 默认不按列宽插入真实换行，代码换行交给格式化工具
o.colorcolumn = "80" -- 默认在第 100 列显示参考线，与 textwidth 独立
o.winborder = "rounded" -- 浮窗默认使用圆角边框，插件显式指定的边框可覆盖此设置
o.splitright = true -- 垂直分屏时，新窗口出现在当前窗口右侧

-- ShaDa 控制退出后保存并在下次启动恢复的历史数据：
-- !：保存以大写字母开头且不含小写字母的全局变量；'100：记住最多 100 个文件的位置标记
-- <50：每个寄存器最多保存 50 行；s10：跳过内容超过 10KiB 的单条数据
-- h：启动时不恢复上次搜索的高亮；:200：保存 200 条命令历史；/100：保存 100 条搜索历史
o.shada = "!,'100,<50,s10,h,:200,/100"

-- completeopt 的缩写，控制原生插入模式补全：
-- menu/menuone：显示候选菜单，只有一个候选时也显示；noinsert：选择前不自动插入候选文本
-- fuzzy：模糊匹配并按匹配分数排序；popup：用额外浮窗显示候选详情
-- 如追加 nosort，则保留候选原顺序，不按模糊匹配分数排序
o.cot = "menu,menuone,noinsert,fuzzy,popup"
o.cia = "kind,abbr,menu" -- completeitemalign 的缩写，原生补全项按类型、名称、附加信息排列

-- wildoptions 的缩写，控制命令行补全：pum 使用弹出菜单，tagfile 在列出标签时显示类型和来源文件
-- fuzzy 启用支持场景下的模糊匹配；当前不适用于文件名和目录名补全
o.wop = "pum,tagfile,fuzzy"

vim.g.ai_cmp = false
