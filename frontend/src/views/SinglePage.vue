<template>
  <div class="min-h-screen flex flex-col">
    <Header />
    <main class="flex-1 max-w-4xl mx-auto w-full px-4 sm:px-6 lg:px-8 py-6 sm:py-8">
      <div v-if="loading" class="py-20 text-center text-slate-400">加载中...</div>
      <div v-else-if="!page" class="card py-20 text-center text-slate-400">
        <div class="text-4xl mb-3">📄</div>
        <p>页面不存在</p>
      </div>
      <article v-else class="card p-6 sm:p-10">
        <h1 class="text-2xl sm:text-3xl font-extrabold text-slate-900 mb-2">{{ page.title }}</h1>
        <div v-if="page.updated_at" class="text-xs text-slate-400 pb-5 mb-6 border-b border-slate-100">
          最后更新：{{ page.updated_at }}
        </div>
        <div class="rich-typography whitespace-pre-wrap" v-html="safeContent"></div>
      </article>
    </main>
    <Footer />
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useRoute } from 'vue-router'
import Header from '@/components/Header.vue'
import Footer from '@/components/Footer.vue'
import api from '@/api'
import { sanitizeHtml, setPageMeta } from '@/utils/format'

const route = useRoute()
const page = ref(null)
const loading = ref(true)

const safeContent = computed(() => sanitizeHtml(page.value?.content || ''))

async function loadPage() {
  loading.value = true
  try {
    page.value = await api.get(`/pages/${route.params.slug}`)
    if (page.value?.title) {
      setPageMeta(`${page.value.seo_title || page.value.title} - 静叙集录`, page.value.seo_desc || '')
    }
  } catch (e) {
    page.value = null
  }
  loading.value = false
}

watch(() => route.params.slug, loadPage)
onMounted(loadPage)
</script>
