<template>
  <div class="min-h-screen flex flex-col">
    <Header />
    <main class="flex-1 max-w-5xl mx-auto w-full px-4 sm:px-6 lg:px-8 py-6 sm:py-8">
      <div class="card p-5 sm:p-6">
        <h1 class="font-extrabold text-lg text-slate-900 mb-4 flex items-center gap-2">🔍 搜索资源</h1>
        <form @submit.prevent="onSearchSubmit" class="flex gap-2.5">
          <input v-model="q"
            class="flex-1 px-4 py-2.5 sm:py-3 rounded-xl border border-slate-200 bg-slate-50/70 focus:bg-white focus:outline-none focus:ring-2 focus:ring-primary-500/20 focus:border-primary-400 text-sm sm:text-base transition-all"
            placeholder="输入关键词搜索标题或简介..." type="search" />
          <button type="submit" class="btn-primary px-6 text-sm sm:text-base shrink-0">搜索</button>
        </form>
        <p v-if="keyword" class="mt-3.5 text-xs sm:text-sm text-slate-500">
          关键词 "<span class="text-primary-600 font-semibold">{{ keyword }}</span>" 共找到 <b class="text-slate-800">{{ total }}</b> 条相关资源
        </p>
      </div>

      <div v-if="loading" class="mt-6 space-y-3">
        <div v-for="n in 4" :key="n" class="card p-5 animate-pulse flex gap-4">
          <div class="w-32 h-24 rounded-xl bg-slate-200 shrink-0"></div>
          <div class="flex-1 space-y-2.5">
            <div class="h-4 bg-slate-200 rounded w-1/4"></div>
            <div class="h-5 bg-slate-200 rounded w-3/4"></div>
            <div class="h-3 bg-slate-100 rounded w-full"></div>
          </div>
        </div>
      </div>

      <div v-else class="mt-6 space-y-3.5">
        <router-link v-for="r in resources" :key="r.id" :to="`/resource/${r.id}`"
          class="card card-hover group p-4 sm:p-5 flex flex-col sm:flex-row gap-4 items-start">
          <div class="w-full sm:w-36 aspect-[16/10] sm:aspect-auto sm:h-24 rounded-xl shrink-0 overflow-hidden bg-slate-100">
            <img v-if="r.cover" :src="r.cover" :alt="r.title" class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300" loading="lazy" />
            <div v-else :class="['w-full h-full bg-gradient-to-br flex items-center justify-center', getCoverTheme(r.category_name).bg]">
              <span class="text-3xl">{{ getCoverTheme(r.category_name).emoji }}</span>
            </div>
          </div>
          <div class="flex-1 min-w-0">
            <div class="flex items-center gap-2 mb-1.5 flex-wrap">
              <span :class="['px-2 py-0.5 rounded-md text-xs font-semibold border', getCatTagColor(r.category_name)]">{{ r.category_name || '未分类' }}</span>
              <span class="text-xs text-slate-400" :title="r.publish_time">{{ formatRelativeTime(r.publish_time) }}</span>
              <span class="text-xs text-slate-400">· {{ formatViews(r.views) }} 浏览</span>
            </div>
            <h2 class="font-bold text-slate-800 group-hover:text-primary-600 transition-colors line-clamp-1 text-base">{{ r.title }}</h2>
            <p class="mt-1 text-xs sm:text-sm text-slate-500 line-clamp-2 leading-relaxed">{{ r.summary }}</p>
          </div>
        </router-link>

        <div v-if="!resources.length && keyword" class="card p-16 text-center text-slate-400">
          <div class="text-5xl mb-3">😔</div>
          <p class="text-sm">没有找到相关资源，换个关键词试试吧</p>
        </div>

        <div v-if="total > pageSize" class="card p-3.5 flex items-center justify-center gap-1.5 flex-wrap">
          <button @click="page = Math.max(1, page - 1)" :disabled="page <= 1"
            class="px-3 h-9 rounded-xl text-xs font-medium border border-slate-200 text-slate-600 hover:bg-slate-50 disabled:opacity-40">上一页</button>
          <button v-for="p in pageRange" :key="p" @click="page = p"
            class="w-9 h-9 rounded-xl text-sm font-medium flex items-center justify-center transition-colors"
            :class="p === page ? 'bg-primary-500 text-white' : 'border border-slate-200 text-slate-600 hover:bg-slate-50'">
            {{ p }}
          </button>
          <button @click="page = Math.min(totalPages, page + 1)" :disabled="page >= totalPages"
            class="px-3 h-9 rounded-xl text-xs font-medium border border-slate-200 text-slate-600 hover:bg-slate-50 disabled:opacity-40">下一页</button>
        </div>
      </div>
    </main>
    <Footer />
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import Header from '@/components/Header.vue'
import Footer from '@/components/Footer.vue'
import api from '@/api'
import { formatRelativeTime, formatViews, getCoverTheme, getCatTagColor, setPageMeta } from '@/utils/format'

const route = useRoute()
const router = useRouter()
const q = ref('')
const keyword = ref('')
const resources = ref([])
const total = ref(0)
const page = ref(1)
const pageSize = 12
const loading = ref(false)

const totalPages = computed(() => Math.max(1, Math.ceil(total.value / pageSize)))
const pageRange = computed(() => {
  const arr = []
  const start = Math.max(1, page.value - 2)
  const end = Math.min(totalPages.value, start + 4)
  for (let i = start; i <= end; i++) arr.push(i)
  return arr
})

function onSearchSubmit() {
  page.value = 1
  doSearch()
}

async function doSearch() {
  keyword.value = q.value.trim()
  if (!keyword.value) {
    resources.value = []
    total.value = 0
    return
  }
  if (route.query.q !== keyword.value) {
    router.replace({ path: '/search', query: { q: keyword.value } })
  }
  setPageMeta(`搜索 "${keyword.value}" - 静叙集录`)
  loading.value = true
  try {
    const data = await api.get('/resources/search', { params: { q: keyword.value, page: page.value, page_size: pageSize } })
    resources.value = data.list || []
    total.value = data.total || 0
  } catch (e) { console.error(e) }
  loading.value = false
}

watch(() => route.query.q, v => {
  const nextQ = v ? String(v) : ''
  if (nextQ !== q.value) {
    q.value = nextQ
    page.value = 1
    if (nextQ) doSearch()
  }
})
watch(page, () => { doSearch(); window.scrollTo({ top: 0, behavior: 'smooth' }) })
onMounted(() => {
  q.value = route.query.q ? String(route.query.q) : ''
  if (q.value) doSearch()
})
</script>
