<template>
  <footer class="mt-16 bg-white border-t border-slate-200/80 text-xs text-slate-500 py-10">
    <div class="max-w-[1680px] mx-auto px-4 sm:px-6 lg:px-8">
      <div class="flex flex-col md:flex-row items-center justify-between gap-5">
        <div class="flex items-center gap-2.5 flex-wrap justify-center md:justify-start">
          <div class="w-7 h-7 rounded-lg bg-gradient-to-tr from-primary-600 to-indigo-400 text-white flex items-center justify-center shadow-sm">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 8h14M5 8a2 2 0 110-4h14a2 2 0 110 4M5 8v10a2 2 0 002 2h10a2 2 0 002-2V8"/></svg>
          </div>
          <span class="font-bold text-sm text-slate-800">{{ settings.site_name || '素材工坊' }}</span>
          <span class="text-slate-300 hidden sm:inline">|</span>
          <span class="text-slate-500">{{ settings.site_desc || '精选创意素材与效率工具分享，每日更新' }}</span>
        </div>
        <nav class="flex items-center gap-5 text-slate-500" aria-label="页脚导航">
          <router-link to="/page/about" class="hover:text-primary-600 transition-colors">关于我们</router-link>
          <router-link to="/page/disclaimer" class="hover:text-primary-600 transition-colors">免责声明</router-link>
          <router-link to="/page/infringement" class="hover:text-primary-600 transition-colors">侵权投诉</router-link>
          <router-link to="/page/contact" class="hover:text-primary-600 transition-colors">联系我们</router-link>
        </nav>
      </div>
      <div class="mt-5 pt-5 border-t border-slate-100 text-center text-slate-400 text-[11px]">
        © {{ new Date().getFullYear() }} {{ settings.site_name || '素材工坊' }} Asset Studio
        <span v-if="settings.site_icp" class="ml-3">{{ settings.site_icp }}</span>
      </div>
      <div class="mt-3 max-w-3xl mx-auto px-2 text-center text-slate-400 text-[11px] leading-relaxed">
        本站所发布的全部内容源于互联网搬运，仅限于小范围内传播学习和文献参考，请在下载后24小时内删除，如果有侵权之处请第一时间联系我们删除。敬请谅解! E-mail：<a href="mailto:ryutyokiliu@qq.com" class="hover:text-primary-600 underline underline-offset-2">ryutyokiliu@qq.com</a>
      </div>
    </div>
  </footer>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import api from '@/api'

const settings = ref({})
onMounted(async () => {
  try {
    const data = await api.get('/settings/public')
    settings.value = data.settings || {}
  } catch (e) {}
})
</script>
