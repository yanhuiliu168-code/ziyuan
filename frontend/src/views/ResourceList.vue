<template>
  <div class="min-h-screen flex flex-col">
    <Header />
    <main class="flex-1 max-w-[1680px] mx-auto w-full px-4 sm:px-6 lg:px-8 py-5 sm:py-6">
      <!-- 移动端横向分类胶囊栏 -->
      <div class="lg:hidden mb-4 -mx-4 px-4 overflow-x-auto no-scrollbar">
        <div class="flex items-center gap-2 w-max pb-1">
          <router-link to="/resources"
            class="px-3.5 py-1.5 rounded-full text-xs font-semibold transition-colors"
            :class="!resolvedCategoryId ? 'bg-primary-500 text-white shadow-sm' : 'bg-white border border-slate-200 text-slate-600'">
            全部资源
          </router-link>
          <router-link v-for="cat in categories" :key="cat.id" :to="`/category/${cat.id}`"
            class="px-3.5 py-1.5 rounded-full text-xs font-medium flex items-center gap-1.5 transition-colors"
            :class="resolvedCategoryId === cat.id ? 'bg-primary-500 text-white shadow-sm' : 'bg-white border border-slate-200 text-slate-600'">
            <CatIcon :name="cat.icon" :size="13" />
            <span>{{ cat.name }}</span>
          </router-link>
        </div>
      </div>

      <div class="flex flex-col lg:flex-row gap-6 items-start">
        <aside class="hidden lg:block w-64 shrink-0 space-y-4 lg:sticky lg:top-20">
          <div class="card p-3">
            <div class="px-3 py-2 text-[11px] font-bold text-slate-400 uppercase tracking-wider border-b border-slate-100 mb-2">资源分类</div>
            <nav class="space-y-0.5" aria-label="资源分类">
              <router-link to="/resources"
                class="flex items-center justify-between px-3 py-2.5 rounded-xl text-sm font-medium transition-colors"
                :class="!resolvedCategoryId && route.name !== 'Tag' ? 'bg-primary-50 text-primary-600 font-semibold' : 'text-slate-600 hover:text-primary-600 hover:bg-slate-50'">
                <span>全部资源</span>
              </router-link>
              <router-link v-for="cat in categories" :key="cat.id" :to="`/category/${cat.id}`"
                class="group flex items-center justify-between px-3 py-2.5 rounded-xl text-sm font-medium transition-all"
                :class="resolvedCategoryId === cat.id ? 'bg-primary-50 text-primary-600 font-semibold' : 'text-slate-600 hover:text-primary-600 hover:bg-slate-50 hover:translate-x-0.5'">
                <span class="flex items-center gap-2 min-w-0">
                  <CatIcon :name="cat.icon" :size="16" class="shrink-0" :class="resolvedCategoryId === cat.id ? 'text-primary-500' : 'text-slate-400 group-hover:text-primary-500'" />
                  <span class="truncate">{{ cat.name }}</span>
                </span>
                <span v-if="cat.resource_count > 0" class="text-[11px] text-slate-400 font-mono">{{ cat.resource_count }}</span>
              </router-link>
            </nav>
          </div>

          <div v-for="card in adCards" :key="card.id"
            class="rounded-2xl p-5 text-white relative overflow-hidden shadow-md"
            :style="{ background: `linear-gradient(135deg, ${card.bg_color || '#6c5ce7'}, ${card.bg_color || '#6c5ce7'}cc)` }">
            <div class="absolute -right-6 -top-6 w-24 h-24 rounded-full bg-white/15 blur-xl pointer-events-none"></div>
            <div class="relative z-10">
              <div class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-white/20 text-[10px] font-semibold mb-2">✦ 精选推荐</div>
              <h4 class="font-bold text-base leading-snug">{{ card.title }}</h4>
              <p class="text-xs text-white/85 mt-1 leading-relaxed">{{ card.description }}</p>
              <a :href="card.link || '#'" target="_blank" rel="noopener noreferrer"
                class="mt-3.5 inline-flex items-center justify-center gap-1 w-full py-2 rounded-xl bg-white text-slate-900 font-bold text-xs hover:bg-white/95 transition-colors">
                {{ card.btn_text || '立即查看' }} →
              </a>
            </div>
          </div>
        </aside>

        <section class="flex-1 w-full min-w-0 space-y-4">
          <div class="card p-4 sm:px-5 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <div>
              <h1 class="font-extrabold text-lg text-slate-900 flex items-center gap-2">
                <template v-if="categoryName">分类：{{ categoryName }}</template>
                <template v-else-if="tagName">标签：#{{ tagName }}</template>
                <template v-else>全部免费资源</template>
                <span class="text-xs font-medium px-2 py-0.5 rounded-full bg-slate-100 text-slate-500">共 {{ total }} 条</span>
              </h1>
            </div>

            <div class="flex items-center gap-2 flex-wrap">
              <div class="flex items-center gap-1 bg-slate-100/80 p-1 rounded-xl">
                <button @click="sort = 'latest'" class="px-2.5 py-1 rounded-lg text-xs font-medium transition-colors"
                  :class="sort === 'latest' ? 'bg-white text-primary-600 shadow-sm font-semibold' : 'text-slate-500 hover:text-slate-700'">最新</button>
                <button @click="sort = 'hot'" class="px-2.5 py-1 rounded-lg text-xs font-medium transition-colors"
                  :class="sort === 'hot' ? 'bg-white text-primary-600 shadow-sm font-semibold' : 'text-slate-500 hover:text-slate-700'">最热</button>
                <button @click="sort = 'recommend'" class="px-2.5 py-1 rounded-lg text-xs font-medium transition-colors"
                  :class="sort === 'recommend' ? 'bg-white text-primary-600 shadow-sm font-semibold' : 'text-slate-500 hover:text-slate-700'">力荐</button>
              </div>
              <div class="inline-flex items-center p-1 rounded-xl bg-slate-100/80">
                <button @click="viewMode = 'list'" type="button" title="列表视图" aria-label="列表视图"
                  class="px-2 py-1 rounded-lg text-xs transition-colors"
                  :class="viewMode === 'list' ? 'bg-white text-primary-600 shadow-sm' : 'text-slate-500'">
                  <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16"/></svg>
                </button>
                <button @click="viewMode = 'grid'" type="button" title="卡片视图" aria-label="卡片视图"
                  class="px-2 py-1 rounded-lg text-xs transition-colors"
                  :class="viewMode === 'grid' ? 'bg-white text-primary-600 shadow-sm' : 'text-slate-500'">
                  <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2V6zM14 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2V6zM4 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2v-2zM14 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2v-2z"/></svg>
                </button>
              </div>
            </div>
          </div>

          <!-- 骨架屏 -->
          <div v-if="loading" class="space-y-3">
            <div v-for="n in 5" :key="n" class="card p-5 animate-pulse flex gap-4">
              <div class="flex-1 space-y-2.5">
                <div class="h-4 bg-slate-200 rounded w-1/3"></div>
                <div class="h-5 bg-slate-200 rounded w-3/4"></div>
                <div class="h-3 bg-slate-100 rounded w-full"></div>
              </div>
              <div class="w-36 h-24 bg-slate-200 rounded-xl shrink-0 hidden sm:block"></div>
            </div>
          </div>

          <!-- 列表视图（默认） -->
          <template v-else-if="viewMode === 'list'">
            <article v-for="r in resources" :key="r.id" class="card card-hover group p-0 overflow-hidden relative">
              <div v-if="r.is_top" class="h-1 bg-gradient-to-r from-secondary-500 via-orange-400 to-amber-400"></div>
              <div class="flex flex-col sm:flex-row gap-4 p-4 sm:p-5">
                <div class="flex-1 flex flex-col justify-between min-w-0">
                  <div>
                    <div class="flex items-center gap-2 mb-1.5 flex-wrap">
                      <span :class="['px-2 py-0.5 rounded-md text-xs font-semibold border', getCatTagColor(r.category_name)]">{{ r.category_name || '未分类' }}</span>
                      <span v-if="r.is_top" class="px-1.5 py-0.5 rounded-md bg-secondary-50 text-secondary-600 text-[10px] font-bold">置顶</span>
                      <span v-if="r.is_recommend" class="px-1.5 py-0.5 rounded-md bg-primary-50 text-primary-600 text-[10px] font-bold">力荐</span>
                      <span class="text-xs text-slate-400" :title="r.publish_time">{{ formatRelativeTime(r.publish_time) }}</span>
                      <span class="text-xs text-slate-400 flex items-center gap-1">
                        <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"/><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"/></svg>
                        {{ formatViews(r.views) }}
                      </span>
                    </div>
                    <router-link :to="`/resource/${r.id}`">
                      <h2 class="font-bold text-slate-800 group-hover:text-primary-600 transition-colors leading-snug text-base">{{ r.title }}</h2>
                    </router-link>
                    <p class="mt-1.5 text-sm text-slate-500 line-clamp-2 leading-relaxed">{{ r.summary }}</p>
                  </div>
                  <div class="flex items-center justify-between pt-3 mt-3 border-t border-slate-100 gap-2">
                    <div class="flex items-center gap-1.5 flex-wrap">
                      <PanIcon v-if="downloadEnabled" v-for="(pan, idx) in (r.pans || []).slice(0, 3)" :key="idx" :name="pan.pan_type" :url="pan.url" :size="20" />
                      <router-link v-for="tag in (r.tags || []).slice(0, 3)" :key="tag.id" :to="`/tag/${tag.id}`" class="tag">#{{ tag.name }}</router-link>
                    </div>
                    <router-link v-if="downloadEnabled" :to="`/resource/${r.id}`" class="inline-flex items-center gap-1 px-4 py-1.5 rounded-full bg-primary-500 text-white text-xs sm:text-sm font-semibold hover:bg-primary-600 shadow-sm shadow-primary-500/20 transition-all whitespace-nowrap">
                      立即获取
                      <svg class="w-3.5 h-3.5 group-hover:translate-x-0.5 transition-transform" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2.5" d="M9 5l7 7-7 7"/></svg>
                    </router-link>
                  </div>
                </div>
                <router-link :to="`/resource/${r.id}`" class="w-full sm:w-44 aspect-[16/10] sm:aspect-auto sm:h-28 rounded-xl overflow-hidden shrink-0 relative border border-slate-100 bg-slate-100">
                  <img v-if="r.cover" :src="r.cover" :alt="r.title" class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300" loading="lazy" />
                  <div v-else :class="['w-full h-full bg-gradient-to-br flex items-center justify-center', getCoverTheme(r.category_name).bg]">
                    <span class="text-4xl drop-shadow-sm">{{ getCoverTheme(r.category_name).emoji }}</span>
                  </div>
                </router-link>
              </div>
            </article>
          </template>

          <!-- 卡片网格视图 -->
          <div v-else class="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 xl:grid-cols-4 gap-4">
            <router-link v-for="r in resources" :key="r.id" :to="`/resource/${r.id}`"
              class="card card-hover group p-0 overflow-hidden flex flex-col">
              <div class="relative aspect-[16/10] overflow-hidden bg-slate-100 shrink-0">
                <img v-if="r.cover" :src="r.cover" :alt="r.title" class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500" loading="lazy" />
                <div v-else :class="['w-full h-full bg-gradient-to-br flex items-center justify-center', getCoverTheme(r.category_name).bg]">
                  <span class="text-4xl">{{ getCoverTheme(r.category_name).emoji }}</span>
                </div>
                <span class="absolute top-2 left-2 px-2 py-0.5 rounded-lg text-[10px] font-semibold backdrop-blur-md bg-slate-900/55 text-white">{{ r.category_name || '未分类' }}</span>
                <div v-if="r.pans?.length" class="absolute bottom-2 right-2 flex items-center gap-1">
                  <PanIcon v-if="downloadEnabled" v-for="(pan, idx) in r.pans.slice(0, 3)" :key="idx" :name="pan.pan_type" :url="pan.url" :size="20" class="ring-1 ring-white/80" />
                </div>
              </div>
              <div class="p-3.5 flex-1 flex flex-col">
                <h2 class="font-bold text-slate-800 group-hover:text-primary-600 transition-colors text-sm line-clamp-2">{{ r.title }}</h2>
                <p class="mt-1.5 text-xs text-slate-500 line-clamp-2">{{ r.summary }}</p>
                <div class="mt-auto pt-3 flex items-center justify-between text-[11px] text-slate-400">
                  <span>{{ formatRelativeTime(r.publish_time) }}</span>
                  <span>{{ formatViews(r.views) }} 浏览</span>
                </div>
              </div>
            </router-link>
          </div>

          <div v-if="!loading && !resources.length" class="card p-16 text-center text-slate-400">
            <div class="text-5xl mb-3">📭</div>
            <p class="text-sm">该分类或标签下暂无资源</p>
          </div>

          <div v-if="total > pageSize" class="card p-3.5 flex items-center justify-center gap-1.5 flex-wrap">
            <button @click="page = Math.max(1, page - 1)" :disabled="page <= 1"
              class="px-3 h-9 rounded-xl text-xs font-medium border border-slate-200 text-slate-600 hover:bg-slate-50 disabled:opacity-40">
              上一页
            </button>
            <button v-for="p in pageRange" :key="p" @click="page = p"
              class="w-9 h-9 rounded-xl text-sm font-medium flex items-center justify-center transition-colors"
              :class="p === page ? 'bg-primary-500 text-white' : 'border border-slate-200 text-slate-600 hover:bg-slate-50'">
              {{ p }}
            </button>
            <button @click="page = Math.min(totalPages, page + 1)" :disabled="page >= totalPages"
              class="px-3 h-9 rounded-xl text-xs font-medium border border-slate-200 text-slate-600 hover:bg-slate-50 disabled:opacity-40">
              下一页
            </button>
            <span class="text-xs text-slate-400 ml-2">共 {{ total }} 条</span>
          </div>
        </section>
      </div>
    </main>
    <Footer />
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useRoute } from 'vue-router'
import Header from '@/components/Header.vue'
import Footer from '@/components/Footer.vue'
import CatIcon from '@/components/CatIcon.vue'
import PanIcon from '@/components/PanIcon.vue'
import api from '@/api'
import { formatRelativeTime, formatViews, getCoverTheme, getCatTagColor, setPageMeta } from '@/utils/format'

const route = useRoute()
const resources = ref([])
const categories = ref([])
const adCards = ref([])
const total = ref(0)
const page = ref(1)
const pageSize = 12
const loading = ref(true)
const viewMode = ref('list')
const sort = ref(route.query.sort ? String(route.query.sort) : 'latest')
const siteSettings = ref({})
const downloadEnabled = computed(() => String(siteSettings.value.download_status ?? '1') !== '0')

async function loadSiteSettings() {
  try { const s = (await api.get('/settings/public')) || {}; siteSettings.value = s.settings || {} } catch (e) {}
}

const rawCategoryParam = computed(() => route.name === 'Category' ? route.params.id : null)
const rawTagParam = computed(() => route.name === 'Tag' ? route.params.id : null)

const resolvedCategoryId = ref(null)
const categoryName = ref('')
const tagName = ref('')

const totalPages = computed(() => Math.max(1, Math.ceil(total.value / pageSize)))

const pageRange = computed(() => {
  const arr = []
  const start = Math.max(1, page.value - 2)
  const end = Math.min(totalPages.value, start + 4)
  for (let i = start; i <= end; i++) arr.push(i)
  return arr
})

async function loadCategories() {
  categories.value = await api.get('/categories') || []
}

async function loadAdCards() {
  try { adCards.value = await api.get('/ad-cards') || [] } catch (e) {}
}

async function loadResources() {
  loading.value = true
  try {
    const params = { page: page.value, page_size: pageSize, sort: sort.value }
    if (rawCategoryParam.value) params.category_id = rawCategoryParam.value
    if (rawTagParam.value) params.tag_id = rawTagParam.value
    const data = await api.get('/resources', { params })
    resources.value = data.list || []
    total.value = data.total || 0

    resolvedCategoryId.value = data.category?.id || null
    categoryName.value = data.category?.name || ''
    tagName.value = data.tag?.name || (rawTagParam.value && !/^\d+$/.test(String(rawTagParam.value)) ? String(rawTagParam.value) : '')

    if (categoryName.value) setPageMeta(`${categoryName.value} - 静叙集录`)
    else if (tagName.value) setPageMeta(`#${tagName.value} - 静叙集录`)
    else setPageMeta('全部内容 - 静叙集录')
  } catch (e) { console.error(e) }
  loading.value = false
}

watch(() => [route.name, route.params.id, route.query.sort], () => {
  if (route.query.sort) sort.value = String(route.query.sort)
  page.value = 1
  loadResources()
})
watch(sort, () => { page.value = 1; loadResources() })
watch(page, () => { loadResources(); window.scrollTo({ top: 0, behavior: 'smooth' }) })

onMounted(async () => {
  await loadCategories()
  loadSiteSettings()
  loadAdCards()
  loadResources()
})
</script>
