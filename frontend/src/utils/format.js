// 格式化相对时间（兼容 YYYY-MM-DD HH:mm:ss）
export function formatRelativeTime(dateStr) {
  if (!dateStr) return ''
  const normalized = String(dateStr).replace(/-/g, '/')
  const date = new Date(normalized)
  if (Number.isNaN(date.getTime())) return String(dateStr).slice(0, 10)

  const now = new Date()
  const diffSec = Math.floor((now.getTime() - date.getTime()) / 1000)
  if (diffSec < 60 && diffSec >= 0) return '刚刚'
  if (diffSec < 3600 && diffSec > 0) return `${Math.floor(diffSec / 60)} 分钟前`
  if (diffSec < 86400 && diffSec > 0) return `${Math.floor(diffSec / 3600)} 小时前`
  if (diffSec < 172800 && diffSec > 0) return '昨天'
  if (diffSec < 604800 && diffSec > 0) return `${Math.floor(diffSec / 86400)} 天前`

  const y = date.getFullYear()
  const m = String(date.getMonth() + 1).padStart(2, '0')
  const d = String(date.getDate()).padStart(2, '0')
  return y === now.getFullYear() ? `${m}-${d}` : `${y}-${m}-${d}`
}

// 格式化浏览量（超 1 万展示为 1.2w）
export function formatViews(views) {
  const num = Number(views) || 0
  if (num >= 10000) {
    return (num / 10000).toFixed(1).replace(/\.0$/, '') + 'w'
  }
  return num.toLocaleString()
}

// 兼容 HTTPS 与非 HTTPS（纯 IP HTTP）环境的一键复制
export async function copyText(text) {
  if (!text) return false
  if (navigator.clipboard && window.isSecureContext) {
    try {
      await navigator.clipboard.writeText(text)
      return true
    } catch (e) {}
  }
  try {
    const textarea = document.createElement('textarea')
    textarea.value = text
    textarea.style.position = 'fixed'
    textarea.style.left = '-9999px'
    textarea.style.top = '-9999px'
    document.body.appendChild(textarea)
    textarea.focus()
    textarea.select()
    const ok = document.execCommand('copy')
    document.body.removeChild(textarea)
    return ok
  } catch (e) {
    return false
  }
}

// 轻量前端 HTML 安全清理（防范 XSS）
export function sanitizeHtml(html) {
  if (!html) return ''
  try {
    const doc = new DOMParser().parseFromString(String(html), 'text/html')
    doc.querySelectorAll('script, style, object, embed, form').forEach(el => el.remove())
    doc.querySelectorAll('*').forEach(el => {
      for (const attr of Array.from(el.attributes)) {
        const name = attr.name.toLowerCase()
        const val = attr.value.trim().toLowerCase()
        if (name.startsWith('on')) {
          el.removeAttribute(attr.name)
        } else if ((name === 'href' || name === 'src') && val.startsWith('javascript:')) {
          el.removeAttribute(attr.name)
        }
      }
    })
    return doc.body.innerHTML
  } catch (e) {
    return String(html).replace(/<script[\s\S]*?>[\s\S]*?<\/script>/gi, '')
  }
}

// 动态更新页面 SEO 标题与 Meta 描述
export function setPageMeta(title, description) {
  if (title) document.title = title
  if (description) {
    let meta = document.querySelector('meta[name="description"]')
    if (!meta) {
      meta = document.createElement('meta')
      meta.setAttribute('name', 'description')
      document.head.appendChild(meta)
    }
    meta.setAttribute('content', String(description).slice(0, 160))
  }
}

const COVER_THEMES = {
  '软件工具': { emoji: '💻', bg: 'from-sky-500/15 via-indigo-500/10 to-cyan-500/20' },
  '网赚副业': { emoji: '💰', bg: 'from-amber-500/15 via-orange-500/10 to-yellow-500/20' },
  '思维导图': { emoji: '🧠', bg: 'from-violet-500/15 via-purple-500/10 to-fuchsia-500/20' },
  '学习资料': { emoji: '📚', bg: 'from-blue-500/15 via-indigo-500/10 to-sky-500/20' },
  '模板素材': { emoji: '🎨', bg: 'from-pink-500/15 via-rose-500/10 to-orange-500/20' },
  '电子书库': { emoji: '📖', bg: 'from-emerald-500/15 via-teal-500/10 to-cyan-500/20' },
  '影视合集': { emoji: '🎬', bg: 'from-rose-500/15 via-red-500/10 to-amber-500/20' },
  '音乐精选': { emoji: '🎵', bg: 'from-teal-500/15 via-emerald-500/10 to-green-500/20' },
  '软件区': { emoji: '🖥️', bg: 'from-sky-500/15 via-cyan-500/10 to-blue-500/20' },
  '教程区': { emoji: '📚', bg: 'from-violet-500/15 via-fuchsia-500/10 to-pink-500/20' },
  '图片区': { emoji: '🖼️', bg: 'from-amber-500/15 via-orange-500/10 to-yellow-500/20' },
  '音乐区': { emoji: '🎵', bg: 'from-emerald-500/15 via-teal-500/10 to-cyan-500/20' },
  '视频区': { emoji: '🎬', bg: 'from-rose-500/15 via-red-500/10 to-orange-500/20' },
  '文档区': { emoji: '📄', bg: 'from-slate-500/15 via-gray-500/10 to-zinc-500/20' },
  '源码区': { emoji: '💻', bg: 'from-indigo-500/15 via-blue-500/10 to-sky-500/20' },
  '工具区': { emoji: '🛠️', bg: 'from-lime-500/15 via-green-500/10 to-emerald-500/20' },
  '网盘区': { emoji: '☁️', bg: 'from-blue-500/15 via-sky-500/10 to-indigo-500/20' }
}

const CAT_TAG_COLORS = {
  '软件工具': 'bg-sky-50 text-sky-700 border-sky-200/70',
  '网赚副业': 'bg-amber-50 text-amber-700 border-amber-200/70',
  '思维导图': 'bg-violet-50 text-violet-700 border-violet-200/70',
  '学习资料': 'bg-blue-50 text-blue-700 border-blue-200/70',
  '模板素材': 'bg-pink-50 text-pink-700 border-pink-200/70',
  '电子书库': 'bg-emerald-50 text-emerald-700 border-emerald-200/70',
  '影视合集': 'bg-rose-50 text-rose-700 border-rose-200/70',
  '音乐精选': 'bg-teal-50 text-teal-700 border-teal-200/70',
  '软件区': 'bg-sky-50 text-sky-700 border-sky-200/70',
  '教程区': 'bg-violet-50 text-violet-700 border-violet-200/70',
  '图片区': 'bg-amber-50 text-amber-700 border-amber-200/70',
  '音乐区': 'bg-emerald-50 text-emerald-700 border-emerald-200/70',
  '视频区': 'bg-rose-50 text-rose-700 border-rose-200/70',
  '文档区': 'bg-slate-100 text-slate-700 border-slate-200/70',
  '源码区': 'bg-indigo-50 text-indigo-700 border-indigo-200/70',
  '工具区': 'bg-lime-50 text-lime-700 border-lime-200/70',
  '网盘区': 'bg-blue-50 text-blue-700 border-blue-200/70'
}

export function getCoverTheme(catName) {
  return COVER_THEMES[catName] || { emoji: '📦', bg: 'from-primary-500/15 via-indigo-500/10 to-secondary-500/15' }
}

export function getCatTagColor(catName) {
  return CAT_TAG_COLORS[catName] || 'bg-primary-50 text-primary-700 border-primary-200/70'
}
