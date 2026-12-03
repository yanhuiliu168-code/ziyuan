<template>
  <header class="sticky top-0 z-50 bg-white/90 backdrop-blur-md border-b border-slate-200/80 shadow-[0_1px_12px_rgba(15,23,42,0.04)]">
    <div class="max-w-[1680px] mx-auto px-4 sm:px-6 lg:px-8 h-16 flex items-center justify-between gap-4">
      <div class="flex items-center gap-6 lg:gap-8 min-w-0">
        <router-link to="/" class="flex items-center gap-2.5 group shrink-0">
          <img v-if="settings.site_logo" :src="settings.site_logo" :alt="settings.site_name || '静叙集录'" class="w-9 h-9 rounded-xl object-cover shadow-sm" />
          <div v-else class="w-9 h-9 sm:w-10 sm:h-10 rounded-xl bg-gradient-to-tr from-primary-600 via-primary-500 to-indigo-400 flex items-center justify-center text-white shadow-md shadow-primary-500/25 group-hover:scale-105 transition-transform">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 8h14M5 8a2 2 0 110-4h14a2 2 0 110 4M5 8v10a2 2 0 002 2h10a2 2 0 002-2V8m-9 4h4"/></svg>
          </div>
          <div>
            <span class="text-base sm:text-lg font-extrabold text-slate-900 tracking-tight block leading-tight">{{ settings.site_name || '静叙集录' }}</span>
            <span class="text-[10px] text-slate-400 tracking-[0.14em] leading-none hidden sm:block mt-0.5">ASSET STUDIO</span>
          </div>
        </router-link>

        <nav class="hidden md:flex items-center gap-1 font-medium text-sm" aria-label="主导航">
          <template v-for="nav in navs" :key="nav.id">
            <a v-if="isExternal(nav.link)" :href="nav.link" :target="nav.target === 1 ? '_blank' : undefined" rel="noopener noreferrer"
              class="px-3.5 py-2 rounded-xl text-slate-600 hover:text-primary-600 hover:bg-slate-50 transition-colors">
              {{ nav.name }}
            </a>
            <router-link v-else :to="nav.link" :target="nav.target === 1 ? '_blank' : undefined"
              class="px-3.5 py-2 rounded-xl transition-colors"
              :class="isActiveNav(nav.link) ? 'text-primary-600 bg-primary-50/90 font-semibold' : 'text-slate-600 hover:text-primary-600 hover:bg-slate-50'">
              {{ nav.name }}
            </router-link>
          </template>
        </nav>
      </div>

      <div class="flex items-center gap-2.5">
        <form @submit.prevent="goSearch" class="relative hidden sm:block w-52 lg:w-72" role="search">
          <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none text-slate-400">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"/></svg>
          </div>
          <input v-model="searchKeyword"
            class="w-full pl-9 pr-14 py-2 text-sm bg-slate-100/80 border border-slate-200/80 rounded-xl focus:bg-white focus:outline-none focus:ring-2 focus:ring-primary-500/20 focus:border-primary-400 transition-all placeholder:text-slate-400"
            placeholder="搜工具、教程、关键词..." type="search" aria-label="搜索资源">
          <button type="submit" class="absolute inset-y-1 right-1 px-3 bg-primary-500 text-white rounded-lg text-xs font-medium hover:bg-primary-600 transition-colors">搜索</button>
        </form>

        <button type="button" @click="mobileMenuOpen = !mobileMenuOpen"
          class="md:hidden w-10 h-10 rounded-xl border border-slate-200 bg-white flex items-center justify-center text-slate-600 hover:text-primary-600 hover:border-primary-200 transition-colors"
          :aria-expanded="mobileMenuOpen" aria-label="展开或收起菜单">
          <svg v-if="!mobileMenuOpen" class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16"/>
          </svg>
          <svg v-else class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
          </svg>
        </button>
      </div>
    </div>

    <!-- 移动端抽屉菜单 -->
    <div v-if="mobileMenuOpen" class="md:hidden border-t border-slate-100 bg-white px-4 py-3 space-y-3 shadow-lg">
      <form @submit.prevent="goSearch" class="relative sm:hidden" role="search">
        <input v-model="searchKeyword"
          class="w-full pl-3.5 pr-16 py-2 text-sm bg-slate-100 border border-slate-200 rounded-xl focus:bg-white focus:outline-none focus:border-primary-400"
          placeholder="搜工具、教程、关键词..." type="search">
        <button type="submit" class="absolute inset-y-1 right-1 px-3.5 bg-primary-500 text-white rounded-lg text-xs font-medium">搜索</button>
      </form>
      <nav class="flex flex-wrap gap-2" aria-label="移动端主导航">
        <template v-for="nav in navs" :key="nav.id">
          <a v-if="isExternal(nav.link)" :href="nav.link" :target="nav.target === 1 ? '_blank' : undefined" rel="noopener noreferrer"
            @click="mobileMenuOpen = false"
            class="px-3.5 py-2 rounded-xl text-sm font-medium bg-slate-50 text-slate-700">
            {{ nav.name }}
          </a>
          <router-link v-else :to="nav.link" @click="mobileMenuOpen = false"
            class="px-3.5 py-2 rounded-xl text-sm font-medium transition-colors"
            :class="isActiveNav(nav.link) ? 'bg-primary-500 text-white' : 'bg-slate-50 text-slate-700'">
            {{ nav.name }}
          </router-link>
        </template>
      </nav>
    </div>

    <!-- 顶部公告栏 -->
    <div v-if="announcement" class="py-2 px-4 text-xs sm:text-sm flex items-center justify-center gap-2 border-t"
      :style="{ background: announcementColor + '14', borderColor: announcementColor + '28' }">
      <span class="px-2 py-0.5 rounded-full text-[11px] font-bold text-white shrink-0" :style="{ background: announcementColor }">公告</span>
      <span class="text-slate-700 line-clamp-1">{{ announcement }}</span>
    </div>
  </header>
</template>

<script setup>
import { ref, onMounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import api from '@/api'

const route = useRoute()
const router = useRouter()

const navs = ref([])
const settings = ref({})
const announcement = ref('')
const announcementColor = ref('#6c5ce7')
const searchKeyword = ref(route.query.q ? String(route.query.q) : '')
const mobileMenuOpen = ref(false)

function isExternal(link) {
  return /^https?:\/\//i.test(link || '')
}

function isActiveNav(link) {
  if (!link) return false
  if (link === '/') return route.path === '/'
  return decodeURIComponent(route.path) === decodeURIComponent(link)
}

watch(() => route.query.q, (val) => {
  if (route.path === '/search') {
    searchKeyword.value = val ? String(val) : ''
  }
})

watch(() => route.fullPath, () => {
  mobileMenuOpen.value = false
})

onMounted(async () => {
  try {
    const data = await api.get('/settings/public')
    navs.value = data.navs || []
    settings.value = data.settings || {}
    announcement.value = data.announcement || ''
    announcementColor.value = data.announcement_color || '#6c5ce7'
  } catch (e) {
    console.error(e)
  }
})

function goSearch() {
  const kw = searchKeyword.value.trim()
  if (kw) {
    mobileMenuOpen.value = false
    router.push({ path: '/search', query: { q: kw } })
  }
}
</script>
