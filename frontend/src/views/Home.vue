<template>
  <div class="min-h-screen flex flex-col">
    <Header />

    <main class="flex-1 max-w-[1680px] mx-auto w-full px-4 sm:px-6 lg:px-8 py-5 sm:py-6">
      <!-- 移动端横向可滑动分类胶囊栏（避免移动端首屏被侧边栏占满） -->
      <div class="lg:hidden mb-4 -mx-4 px-4 overflow-x-auto no-scrollbar">
        <div class="flex items-center gap-2 w-max pb-1">
          <router-link to="/" class="px-3.5 py-1.5 rounded-full text-xs font-semibold bg-primary-500 text-white shadow-sm">
            全部资源
          </router-link>
          <router-link v-for="cat in categories" :key="cat.id" :to="`/category/${cat.id}`"
            class="px-3.5 py-1.5 rounded-full text-xs font-medium bg-white border border-slate-200/80 text-slate-600 hover:border-primary-300 hover:text-primary-600 flex items-center gap-1.5">
            <CatIcon :name="cat.icon" :size="13" />
            <span>{{ cat.name }}</span>
          </router-link>
        </div>
      </div>

      <div class="flex flex-col lg:flex-row gap-6 items-start">
        <!-- 左侧边栏（PC 端常驻） -->
        <aside class="hidden lg:block w-64 shrink-0 space-y-4 lg:sticky lg:top-20">
          <div class="card p-3">
            <div class="px-3 py-2 text-[11px] font-bold text-slate-400 uppercase tracking-wider border-b border-slate-100 mb-2 flex items-center justify-between">
              <span>资源分类</span>
              <span class="font-normal text-slate-300">{{ categories.length }}</span>
            </div>
            <nav class="space-y-0.5" aria-label="资源分类导航">
              <router-link to="/"
                class="flex items-center justify-between px-3 py-2.5 rounded-xl bg-primary-50/90 text-primary-600 font-semibold text-sm transition-all">
                <span class="flex items-center gap-2">
                  <span class="w-1.5 h-4 rounded-full bg-primary-500"></span>
                  全部资源
                </span>
                <span class="text-[11px] px-1.5 py-0.5 rounded-md bg-white/80 text-primary-600 font-medium">{{ total }}</span>
              </router-link>
              <router-link v-for="cat in categories" :key="cat.id" :to="`/category/${cat.id}`"
                class="group flex items-center justify-between px-3 py-2.5 rounded-xl text-slate-600 hover:text-primary-600 hover:bg-slate-50/90 hover:translate-x-0.5 transition-all text-sm font-medium">
                <span class="flex items-center gap-2 min-w-0">
                  <CatIcon :name="cat.icon" :size="16" class="text-slate-400 group-hover:text-primary-500 shrink-0 transition-colors" />
                  <span class="truncate">{{ cat.name }}</span>
                </span>
                <span v-if="cat.resource_count > 0" class="text-[11px] text-slate-400 group-hover:text-primary-500 font-mono">{{ cat.resource_count }}</span>
              </router-link>
            </nav>
          </div>

          <!-- 独立圆角渐变广告卡片（去除双重白框内边距） -->
          <div v-for="card in adCards" :key="card.id"
            class="rounded-2xl p-5 text-white relative overflow-hidden shadow-md transition-transform hover:-translate-y-0.5"
            :style="{ background: `linear-gradient(135deg, ${card.bg_color || '#6c5ce7'}, ${card.bg_color || '#6c5ce7'}cc)` }">
            <div class="absolute -right-6 -top-6 w-24 h-24 rounded-full bg-white/15 blur-xl pointer-events-none"></div>
            <div class="absolute -left-6 -bottom-8 w-24 h-24 rounded-full bg-black/10 blur-xl pointer-events-none"></div>
            <div class="relative z-10">
              <div class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-white/20 backdrop-blur-sm text-[10px] font-semibold tracking-wide mb-2.5">
                ✦ 精选推荐
              </div>
              <h4 class="font-bold text-base leading-snug">{{ card.title }}</h4>
              <p class="text-xs text-white/85 mt-1.5 leading-relaxed">{{ card.description }}</p>
              <a :href="card.link || '#'" target="_blank" rel="noopener noreferrer"
                class="mt-4 inline-flex items-center justify-center gap-1.5 w-full py-2 rounded-xl bg-white text-slate-900 font-bold text-xs shadow-sm hover:bg-white/95 transition-colors">
                {{ card.btn_text || '立即查看' }}
                <span aria-hidden="true">→</span>
              </a>
            </div>
          </div>
        </aside>

        <!-- 中间主内容区 -->
        <section class="flex-1 w-full min-w-0 space-y-4">
          <!-- 轻量级 Hero 视觉引导区 -->
          <div class="relative rounded-2xl overflow-hidden border border-primary-100/80 bg-gradient-to-br from-white via-primary-50/40 to-indigo-50/70 p-5 sm:p-6 shadow-card">
            <div class="absolute inset-0 bg-grid-pattern opacity-60 pointer-events-none"></div>
            <div class="relative z-10 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
              <div class="space-y-1.5">
                <div class="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full bg-primary-100/80 text-primary-700 text-[11px] font-semibold">
                  <span class="w-1.5 h-1.5 rounded-full bg-emerald-500 animate-pulse"></span>
                  全站免费 · 每日精选更新
                </div>
                <h1 class="text-xl sm:text-2xl font-extrabold text-slate-900 tracking-tight">
                  {{ siteSettings.site_name || '静叙集录' }}
                </h1>
                <p class="text-xs sm:text-sm text-slate-500 max-w-xl">
                  {{ siteSettings.site_desc || '汇聚全网硬核生产力工具、实战教程与免版权数字素材，直达高速网盘。' }}
                </p>
              </div>
              <div class="flex items-center gap-3 shrink-0">
                <div class="px-4 py-2.5 rounded-xl bg-white/90 backdrop-blur border border-slate-200/70 text-center shadow-sm">
                  <div class="text-lg font-extrabold text-primary-600 leading-none">{{ total }}</div>
                  <div class="text-[11px] text-slate-400 mt-1">收录资源</div>
                </div>
                <div class="px-4 py-2.5 rounded-xl bg-white/90 backdrop-blur border border-slate-200/70 text-center shadow-sm">
                  <div class="text-lg font-extrabold text-slate-800 leading-none">{{ categories.length }}</div>
                  <div class="text-[11px] text-slate-400 mt-1">精选分类</div>
                </div>
              </div>
            </div>
            <div v-if="hotTags.length" class="relative z-10 mt-4 pt-3 border-t border-primary-100/60 flex items-center gap-2 flex-wrap text-xs">
              <span class="text-slate-400 font-medium">热门标签：</span>
              <router-link v-for="t in hotTags.slice(0, 8)" :key="t.id" :to="`/tag/${t.id}`"
                class="px-2.5 py-0.5 rounded-full bg-white/90 border border-slate-200/80 text-slate-600 hover:border-primary-300 hover:text-primary-600 transition-colors">
                #{{ t.name }}
              </router-link>
            </div>
          </div>

          <!-- 排序 Tab + 卡片/列表视图切换器 -->
          <div class="card px-3.5 py-2.5 flex items-center justify-between gap-3 flex-wrap">
            <div class="flex items-center gap-1" role="tablist">
              <button @click="sort = 'latest'" role="tab" :aria-selected="sort === 'latest'"
                class="px-3.5 py-1.5 rounded-xl text-sm transition-all"
                :class="sort === 'latest' ? 'bg-primary-500 text-white font-semibold shadow-sm shadow-primary-500/25' : 'text-slate-600 font-medium hover:bg-slate-50 hover:text-slate-900'">
                最新发布
              </button>
              <button @click="sort = 'hot'" role="tab" :aria-selected="sort === 'hot'"
                class="px-3.5 py-1.5 rounded-xl text-sm transition-all"
                :class="sort === 'hot' ? 'bg-primary-500 text-white font-semibold shadow-sm shadow-primary-500/25' : 'text-slate-600 font-medium hover:bg-slate-50 hover:text-slate-900'">
                最热排行
              </button>
              <button @click="sort = 'recommend'" role="tab" :aria-selected="sort === 'recommend'"
                class="px-3.5 py-1.5 rounded-xl text-sm transition-all"
                :class="sort === 'recommend' ? 'bg-primary-500 text-white font-semibold shadow-sm shadow-primary-500/25' : 'text-slate-600 font-medium hover:bg-slate-50 hover:text-slate-900'">
                站长力荐
              </button>
            </div>

            <div class="inline-flex items-center p-1 rounded-xl bg-slate-100/90 border border-slate-200/60" aria-label="切换视图模式">
              <button @click="viewMode = 'grid'" type="button" title="卡片视图" aria-label="卡片视图"
                class="px-2.5 py-1 rounded-lg text-xs font-medium flex items-center gap-1 transition-all"
                :class="viewMode === 'grid' ? 'bg-white text-primary-600 shadow-sm' : 'text-slate-500 hover:text-slate-700'">
                <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2V6zM14 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2V6zM4 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2v-2zM14 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2v-2z"/></svg>
                <span class="hidden sm:inline">卡片</span>
              </button>
              <button @click="viewMode = 'list'" type="button" title="列表视图" aria-label="列表视图"
                class="px-2.5 py-1 rounded-lg text-xs font-medium flex items-center gap-1 transition-all"
                :class="viewMode === 'list' ? 'bg-white text-primary-600 shadow-sm' : 'text-slate-500 hover:text-slate-700'">
                <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16"/></svg>
                <span class="hidden sm:inline">列表</span>
              </button>
            </div>
          </div>

          <!-- 骨架屏加载态 -->
          <div v-if="loading" class="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 xl:grid-cols-4 gap-4">
            <div v-for="n in 8" :key="n" class="card p-0 overflow-hidden animate-pulse">
              <div class="aspect-[16/10] bg-slate-200/70"></div>
              <div class="p-3.5 space-y-2.5">
                <div class="h-4 bg-slate-200/80 rounded w-5/6"></div>
                <div class="h-3 bg-slate-100 rounded w-full"></div>
                <div class="h-3 bg-slate-100 rounded w-2/3"></div>
              </div>
            </div>
          </div>

          <!-- 卡片网格视图（默认） -->
          <div v-else-if="viewMode === 'grid'" class="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 xl:grid-cols-4 gap-4">
            <router-link v-for="r in resources" :key="r.id" :to="`/resource/${r.id}`"
              class="card card-hover group p-0 overflow-hidden flex flex-col">
              <div class="relative aspect-[16/10] overflow-hidden bg-slate-100 shrink-0">
                <img v-if="r.cover" :src="r.cover" :alt="r.title" class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500" loading="lazy" />
                <div v-else :class="['w-full h-full bg-gradient-to-br flex items-center justify-center', getCoverTheme(r.category_name).bg]">
                  <span class="text-4xl drop-shadow-sm">{{ getCoverTheme(r.category_name).emoji }}</span>
                </div>
                <div class="absolute inset-0 bg-gradient-to-t from-black/35 via-transparent to-transparent opacity-60 group-hover:opacity-80 transition-opacity pointer-events-none"></div>

                <!-- 左上角悬浮毛玻璃分类标 -->
                <div class="absolute top-2.5 left-2.5 flex items-center gap-1.5">
                  <span class="px-2 py-0.5 rounded-lg text-[10px] font-semibold backdrop-blur-md bg-slate-900/55 text-white">
                    {{ r.category_name || '未分类' }}
                  </span>
                  <span v-if="r.is_top" class="px-2 py-0.5 rounded-lg text-[10px] font-bold bg-gradient-to-r from-secondary-500 to-orange-500 text-white shadow-sm">
                    置顶
                  </span>
                  <span v-else-if="r.is_recommend" class="px-2 py-0.5 rounded-lg text-[10px] font-bold bg-primary-500/95 text-white shadow-sm">
                    力荐
                  </span>
                </div>

                <!-- 右下角网盘品牌图标预览 -->
                <div v-if="downloadEnabled && r.pans?.length" class="absolute bottom-2 right-2 flex items-center gap-1">
                  <PanIcon v-for="(pan, idx) in r.pans.slice(0, 3)" :key="idx" :name="pan.pan_type" :url="pan.url" :size="20" class="shadow-sm ring-1 ring-white/80" />
                </div>
              </div>

              <div class="p-3.5 flex-1 flex flex-col">
                <h2 class="font-bold text-slate-800 group-hover:text-primary-600 transition-colors leading-snug text-[14px] line-clamp-2">
                  {{ r.title }}
                </h2>
                <p class="mt-1.5 text-xs text-slate-500 line-clamp-2 leading-relaxed">{{ r.summary }}</p>

                <div v-if="r.tags?.length" class="mt-2.5 flex flex-wrap gap-1">
                  <span v-for="tag in r.tags.slice(0, 2)" :key="tag.id" class="px-1.5 py-0.5 rounded-md text-[10px] font-medium bg-slate-100 text-slate-500">
                    #{{ tag.name }}
                  </span>
                </div>

                <div class="mt-auto pt-3 flex items-center justify-between text-[11px] text-slate-400 border-t border-slate-100/80">
                  <span :title="r.publish_time">{{ formatRelativeTime(r.publish_time) }}</span>
                  <span class="flex items-center gap-1 font-medium text-slate-400">
                    <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"/><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"/></svg>
                    {{ formatViews(r.views) }}
                  </span>
                </div>
              </div>
            </router-link>
          </div>

          <!-- 紧凑列表视图 -->
          <div v-else class="space-y-3">
            <article v-for="r in resources" :key="r.id" class="card card-hover group p-4 flex flex-col sm:flex-row gap-4">
              <router-link :to="`/resource/${r.id}`" class="w-full sm:w-44 aspect-[16/10] sm:aspect-auto sm:h-28 rounded-xl overflow-hidden shrink-0 relative bg-slate-100">
                <img v-if="r.cover" :src="r.cover" :alt="r.title" class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300" loading="lazy" />
                <div v-else :class="['w-full h-full bg-gradient-to-br flex items-center justify-center', getCoverTheme(r.category_name).bg]">
                  <span class="text-3xl">{{ getCoverTheme(r.category_name).emoji }}</span>
                </div>
                <span v-if="r.is_top" class="absolute top-2 left-2 px-1.5 py-0.5 rounded-md text-[10px] font-bold bg-gradient-to-r from-secondary-500 to-orange-500 text-white">置顶</span>
              </router-link>
              <div class="flex-1 min-w-0 flex flex-col justify-between">
                <div>
                  <div class="flex items-center gap-2 mb-1.5 flex-wrap">
                    <span :class="['px-2 py-0.5 rounded-md text-[11px] font-semibold border', getCatTagColor(r.category_name)]">{{ r.category_name || '未分类' }}</span>
                    <span v-if="r.is_recommend" class="px-1.5 py-0.5 rounded-md bg-primary-50 text-primary-600 text-[10px] font-bold">力荐</span>
                    <span class="text-xs text-slate-400" :title="r.publish_time">{{ formatRelativeTime(r.publish_time) }}</span>
                    <span class="text-xs text-slate-400">· {{ formatViews(r.views) }} 浏览</span>
                  </div>
                  <router-link :to="`/resource/${r.id}`">
                    <h2 class="font-bold text-slate-800 group-hover:text-primary-600 transition-colors text-base leading-snug line-clamp-1">{{ r.title }}</h2>
                  </router-link>
                  <p class="mt-1 text-xs sm:text-sm text-slate-500 line-clamp-2 leading-relaxed">{{ r.summary }}</p>
                </div>
                <div class="flex items-center justify-between pt-2.5 mt-2 border-t border-slate-100/80 gap-2">
                  <div class="flex items-center gap-1.5 flex-wrap">
                    <PanIcon v-if="downloadEnabled" v-for="(pan, idx) in (r.pans || []).slice(0, 3)" :key="idx" :name="pan.pan_type" :url="pan.url" :size="20" />
                    <span v-for="tag in (r.tags || []).slice(0, 3)" :key="tag.id" class="px-2 py-0.5 rounded-full bg-slate-100 text-slate-500 text-[11px]">#{{ tag.name }}</span>
                  </div>
                  <router-link :to="`/resource/${r.id}`" class="text-xs font-semibold text-primary-600 hover:text-primary-700 shrink-0">
                    查看详情 →
                  </router-link>
                </div>
              </div>
            </article>
          </div>

          <div v-if="!loading && !resources.length" class="card p-16 text-center text-slate-400">
            <div class="text-5xl mb-3">📭</div>
            <p class="text-sm">暂无符合条件的资源</p>
          </div>

          <!-- 分页 -->
          <div v-if="total > pageSize" class="card p-3.5 flex items-center justify-center gap-1.5 flex-wrap">
            <button @click="page = Math.max(1, page - 1)" :disabled="page <= 1"
              class="px-3 h-9 rounded-xl text-xs font-medium border border-slate-200 text-slate-600 hover:bg-slate-50 disabled:opacity-40 disabled:cursor-not-allowed">
              上一页
            </button>
            <button v-for="p in pageRange" :key="p" @click="page = p"
              class="w-9 h-9 rounded-xl text-sm font-medium flex items-center justify-center transition-colors"
              :class="p === page ? 'bg-primary-500 text-white shadow-sm shadow-primary-500/25' : 'border border-slate-200 text-slate-600 hover:bg-slate-50'">
              {{ p }}
            </button>
            <button @click="page = Math.min(totalPages, page + 1)" :disabled="page >= totalPages"
              class="px-3 h-9 rounded-xl text-xs font-medium border border-slate-200 text-slate-600 hover:bg-slate-50 disabled:opacity-40 disabled:cursor-not-allowed">
              下一页
            </button>
            <span class="text-xs text-slate-400 ml-2">共 {{ total }} 条</span>
          </div>
        </section>

        <!-- 右侧边栏 -->
        <aside class="w-full lg:w-72 shrink-0 space-y-5 lg:sticky lg:top-20">
          <div class="card p-5">
            <div class="flex items-center justify-between pb-3 border-b border-slate-100 mb-3.5">
              <h3 class="font-bold text-slate-800 text-sm flex items-center gap-1.5">🔥 热门排行</h3>
              <router-link to="/resources?sort=hot" class="text-xs text-slate-400 hover:text-primary-600">更多 →</router-link>
            </div>
            <div class="space-y-3">
              <router-link v-for="(r, i) in hotResources" :key="r.id" :to="`/resource/${r.id}`" class="flex gap-2.5 group items-start">
                <span class="w-5 h-5 rounded-md text-white font-bold text-[11px] flex items-center justify-center shrink-0 mt-0.5"
                  :class="i === 0 ? 'bg-rose-500' : i === 1 ? 'bg-orange-500' : i === 2 ? 'bg-amber-500' : 'bg-slate-200 !text-slate-500'">{{ i + 1 }}</span>
                <div class="flex-1 min-w-0">
                  <h4 class="text-[13px] font-medium text-slate-700 group-hover:text-primary-600 transition-colors line-clamp-1">{{ r.title }}</h4>
                  <div class="mt-0.5 text-[11px] text-slate-400">{{ formatViews(r.views) }} 次浏览</div>
                </div>
              </router-link>
              <div v-if="!hotResources.length" class="text-xs text-slate-400 text-center py-2">暂无数据</div>
            </div>
          </div>

          <div v-if="recommendResources.length" class="card p-5">
            <div class="flex items-center justify-between pb-3 border-b border-slate-100 mb-3.5">
              <h3 class="font-bold text-slate-800 text-sm flex items-center gap-1.5">⭐ 站长力荐</h3>
              <router-link to="/resources?sort=recommend" class="text-xs text-slate-400 hover:text-primary-600">更多 →</router-link>
            </div>
            <div class="space-y-3">
              <router-link v-for="(r, i) in recommendResources" :key="r.id" :to="`/resource/${r.id}`" class="flex gap-2.5 group items-start">
                <span class="w-5 h-5 rounded-md font-bold text-[11px] flex items-center justify-center shrink-0 mt-0.5"
                  :class="i < 3 ? 'bg-primary-500 text-white' : 'bg-slate-100 text-slate-500'">{{ i + 1 }}</span>
                <div class="flex-1 min-w-0">
                  <h4 class="text-[13px] font-medium text-slate-700 group-hover:text-primary-600 transition-colors line-clamp-1">{{ r.title }}</h4>
                  <div class="mt-0.5 text-[11px] text-slate-400">{{ formatRelativeTime(r.publish_time) }}</div>
                </div>
              </router-link>
            </div>
          </div>

          <div v-if="showFriendLinks && links.length" class="card p-5">
            <h3 class="font-bold text-slate-800 text-sm pb-3 border-b border-slate-100 mb-3">🔗 友情链接</h3>
            <div class="flex flex-wrap gap-2">
              <a v-for="l in links" :key="l.id" :href="l.url" target="_blank" rel="noopener noreferrer"
                class="px-2.5 py-1 rounded-lg bg-slate-50 border border-slate-200/70 text-xs text-slate-600 hover:text-primary-600 hover:border-primary-200 transition-colors">
                {{ l.name }}
              </a>
            </div>
          </div>
        </aside>
      </div>
    </main>

    <Footer />
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import Header from '@/components/Header.vue'
import Footer from '@/components/Footer.vue'
import CatIcon from '@/components/CatIcon.vue'
import PanIcon from '@/components/PanIcon.vue'
import api from '@/api'
import { formatRelativeTime, formatViews, getCoverTheme, getCatTagColor, setPageMeta } from '@/utils/format'

const categories = ref([])
const hotTags = ref([])
const resources = ref([])
const hotResources = ref([])
const recommendResources = ref([])
const adCards = ref([])
const links = ref([])
const siteSettings = ref({})
const showFriendLinks = ref(true)
const loading = ref(true)
const downloadEnabled = computed(() => String(siteSettings.value.download_status ?? '1') !== '0')

const sort = ref('latest')
const viewMode = ref('grid')
const page = ref(1)
const total = ref(0)
const pageSize = 12

const totalPages = computed(() => Math.max(1, Math.ceil(total.value / pageSize)))

const pageRange = computed(() => {
  const arr = []
  const start = Math.max(1, page.value - 2)
  const end = Math.min(totalPages.value, start + 4)
  for (let i = start; i <= end; i++) arr.push(i)
  return arr
})

async function loadData() {
  try {
    const [c, cards, fs, settingsData, tagsData] = await Promise.all([
      api.get('/categories'),
      api.get('/ad-cards'),
      api.get('/friend-links'),
      api.get('/settings/public'),
      api.get('/tags?limit=12')
    ])
    categories.value = c || []
    adCards.value = cards || []
    links.value = fs || []
    hotTags.value = tagsData || []
    if (settingsData?.settings) {
      siteSettings.value = settingsData.settings
      showFriendLinks.value = settingsData.settings.friend_links_status !== '0'
      const s = settingsData.settings
      setPageMeta(
        `${s.site_name || '静叙集录'} - ${s.site_desc || '精选创意素材与效率工具分享'}`,
        s.site_desc || ''
      )
    }
  } catch (e) { console.error(e) }
}

async function loadResources() {
  loading.value = true
  try {
    const data = await api.get('/resources', { params: { sort: sort.value, page: page.value, page_size: pageSize } })
    resources.value = data.list || []
    total.value = data.total || 0
  } catch (e) { console.error(e) }
  loading.value = false
}

async function loadHot() {
  try { hotResources.value = await api.get('/resources/hot?limit=8') || [] } catch (e) {}
}

async function loadRecommend() {
  try { recommendResources.value = await api.get('/resources/recommended?limit=8') || [] } catch (e) {}
}

watch(sort, () => { page.value = 1; loadResources() })
watch(page, () => { loadResources(); window.scrollTo({ top: 0, behavior: 'smooth' }) })

onMounted(() => {
  loadData()
  loadResources()
  loadHot()
  loadRecommend()
})
</script>
