<template>
  <div class="min-h-screen flex flex-col">
    <Header />
    <main class="flex-1 max-w-[1680px] mx-auto w-full px-4 sm:px-6 lg:px-8 py-5 sm:py-6">
      <!-- 配额横幅 -->
      <div v-if="quotaBanner" class="mb-5 p-3.5 rounded-2xl bg-gradient-to-r from-sky-500/10 via-indigo-500/10 to-primary-500/10 border border-sky-200/80 flex items-center gap-3 text-sm">
        <div class="w-9 h-9 rounded-xl bg-sky-500 text-white flex items-center justify-center font-bold text-sm shrink-0 shadow-sm">{{ quotaBanner.remaining }}</div>
        <div class="flex-1 min-w-0 text-slate-700 text-xs sm:text-sm">
          <template v-if="quotaInfo.locked">今日免费观看次数已用完，下载链接已隐藏，看完广告即可解锁</template>
          <template v-else>你还可以免费查看 <b class="text-sky-600">{{ quotaBanner.remaining }}</b> 个资源（已看 {{ quotaBanner.viewed }} / 共 {{ quotaBanner.total }}）</template>
        </div>
        <button v-if="quotaInfo.locked || (quotaBanner.remaining <= 3 && quotaBanner.remaining > 0)" @click="showAdModal"
          class="px-3.5 py-1.5 rounded-xl bg-secondary-500 hover:bg-secondary-600 text-white text-xs font-bold shrink-0 transition-colors shadow-sm">
          📺 看广告 +{{ quotaBanner.next_ad_grant }}
        </button>
      </div>

      <div v-if="loading" class="py-24 text-center text-slate-400">
        <div class="w-8 h-8 border-2 border-primary-200 border-t-primary-500 rounded-full animate-spin mx-auto mb-3"></div>
        <p class="text-sm">正在加载资源详情...</p>
      </div>
      <div v-else-if="!resource" class="card py-24 text-center text-slate-400">
        <div class="text-5xl mb-3">🔍</div>
        <p class="text-base font-medium text-slate-600">资源不存在或已下架</p>
        <router-link to="/" class="mt-4 inline-block btn-primary text-sm">返回首页</router-link>
      </div>

      <template v-else>
        <div class="flex flex-col lg:flex-row gap-6 items-start">
          <!-- 左侧分类栏（PC端） -->
          <aside class="hidden lg:block w-56 shrink-0 space-y-4 lg:sticky lg:top-20">
            <div class="card p-3">
              <div class="px-3 py-2 text-[11px] font-bold text-slate-400 uppercase tracking-wider border-b border-slate-100 mb-2">资源分类</div>
              <nav class="space-y-0.5">
                <router-link to="/resources" class="flex items-center justify-between px-3 py-2 rounded-xl text-slate-600 hover:text-primary-600 hover:bg-slate-50 transition-colors text-sm font-medium">
                  <span>全部资源</span>
                </router-link>
                <router-link v-for="cat in categories" :key="cat.id" :to="`/category/${cat.id}`"
                  class="flex items-center justify-between px-3 py-2 rounded-xl text-sm font-medium transition-colors"
                  :class="cat.id === resource.category_id ? 'bg-primary-50 text-primary-600 font-semibold' : 'text-slate-600 hover:text-primary-600 hover:bg-slate-50'">
                  <span class="flex items-center gap-2 min-w-0">
                    <CatIcon :name="cat.icon" :size="15" class="shrink-0" />
                    <span class="truncate">{{ cat.name }}</span>
                  </span>
                </router-link>
              </nav>
            </div>

            <div v-for="card in adCards" :key="card.id"
              class="rounded-2xl p-4 text-white relative overflow-hidden shadow-md"
              :style="{ background: `linear-gradient(135deg, ${card.bg_color || '#6c5ce7'}, ${card.bg_color || '#6c5ce7'}cc)` }">
              <div class="relative z-10">
                <div class="text-[10px] font-semibold opacity-90 mb-1">✦ 精选推荐</div>
                <h4 class="font-bold text-sm leading-snug">{{ card.title }}</h4>
                <p class="text-xs opacity-85 mt-1">{{ card.description }}</p>
                <a :href="card.link || '#'" target="_blank" rel="noopener noreferrer"
                  class="mt-3 inline-flex items-center justify-center w-full py-1.5 rounded-lg bg-white text-slate-900 font-bold text-xs hover:bg-white/95 transition-colors">
                  {{ card.btn_text || '立即查看' }}
                </a>
              </div>
            </div>
          </aside>

          <!-- 中间正文区 -->
          <section class="flex-1 w-full min-w-0 space-y-5">
            <nav class="text-xs sm:text-sm text-slate-400 flex items-center gap-1.5 flex-wrap" aria-label="面包屑导航">
              <router-link to="/" class="hover:text-primary-600 transition-colors">首页</router-link>
              <span>/</span>
              <router-link to="/resources" class="hover:text-primary-600 transition-colors">全部资源</router-link>
              <template v-if="resource.category_name">
                <span>/</span>
                <router-link :to="`/category/${resource.category_id}`" class="hover:text-primary-600 transition-colors">{{ resource.category_name }}</router-link>
              </template>
            </nav>

            <article class="card p-5 sm:p-8">
              <div class="flex items-center gap-2 mb-3 flex-wrap">
                <span v-if="resource.is_top" class="px-2.5 py-0.5 rounded-full text-xs font-bold bg-secondary-50 text-secondary-600">🔥 置顶推荐</span>
                <router-link v-if="resource.category_name" :to="`/category/${resource.category_id}`"
                  :class="['px-2.5 py-0.5 rounded-full text-xs font-semibold border', getCatTagColor(resource.category_name)]">
                  {{ resource.category_name }}
                </router-link>
                <router-link v-for="tag in resource.tags" :key="tag.id" :to="`/tag/${tag.id}`"
                  class="px-2.5 py-0.5 rounded-full text-xs font-medium bg-slate-100 text-slate-500 hover:bg-primary-50 hover:text-primary-600 transition-colors">
                  #{{ tag.name }}
                </router-link>
              </div>

              <h1 class="text-xl sm:text-2xl md:text-[28px] font-extrabold text-slate-900 leading-snug tracking-tight">{{ resource.title }}</h1>

              <div class="mt-4 pb-5 border-b border-slate-100 flex items-center gap-4 text-xs sm:text-sm text-slate-400 flex-wrap">
                <span class="flex items-center gap-1.5 text-slate-600 font-medium">
                  <span class="w-6 h-6 rounded-full bg-gradient-to-tr from-primary-500 to-indigo-400 text-white flex items-center justify-center text-[11px] font-bold">
                    {{ resource.author?.charAt(0) || '站' }}
                  </span>
                  {{ resource.author || '站长整理' }}
                </span>
                <span :title="resource.publish_time">📅 {{ formatRelativeTime(resource.publish_time) }}</span>
                <span class="flex items-center gap-1">
                  <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"/><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"/></svg>
                  {{ formatViews(resource.views) }} 次浏览
                </span>
                <span v-if="quotaInfo.locked" class="text-secondary-500 font-medium">🔒 下载链接已锁定</span>
                <span v-if="downloadEnabled" class="text-emerald-600 font-medium">📦 共 {{ resource.pans?.length || 0 }} 份网盘</span>
              </div>

              <!-- 封面与相册 -->
              <div v-if="gallery.length" class="mt-6 space-y-3">
                <img v-for="(img, i) in gallery" :key="i" :src="img" :alt="`${resource.title} 预览图 ${i + 1}`"
                  class="w-full h-auto max-h-[520px] rounded-xl object-contain bg-slate-50 border border-slate-100" />
              </div>

              <!-- 资源简介 -->
              <div v-if="resource.summary" class="mt-6 p-4 sm:p-5 rounded-2xl bg-amber-50/70 border border-amber-200/70">
                <div class="flex items-start gap-2.5">
                  <span class="w-5 h-5 rounded-full bg-amber-500 text-white text-xs font-bold flex items-center justify-center shrink-0 mt-0.5">!</span>
                  <div>
                    <h2 class="text-sm font-bold text-amber-800">资源简介</h2>
                    <p class="mt-1 text-sm text-amber-900/80 leading-relaxed whitespace-pre-line break-words">{{ resource.summary }}</p>
                  </div>
                </div>
              </div>

              <!-- 富文本详情 -->
              <div v-if="safeContent" class="mt-6">
                <div class="rich-typography whitespace-pre-wrap" v-html="safeContent"></div>
              </div>
            </article>

            <!-- 正文主下载区（现代化克制渐变 + 网盘网格排版） -->
            <div v-if="downloadEnabled && (resource.pans?.length || quotaInfo.locked)" id="download-section"
              class="card overflow-hidden border-primary-200/80 shadow-lg shadow-primary-500/5">
              <div class="bg-gradient-to-r from-primary-600 via-indigo-600 to-violet-600 px-5 sm:px-6 py-4 flex items-center gap-3">
                <div class="w-10 h-10 rounded-xl bg-white/15 backdrop-blur flex items-center justify-center text-white shrink-0">
                  <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2.2" d="M4 16v1a3 3 0 003 3h10a3 3 0 003-3v-1m-4-4l-4 4m0 0l-4-4m4 4V4"/></svg>
                </div>
                <div class="min-w-0">
                  <h2 class="font-bold text-white text-base">立即获取资源</h2>
                  <p class="text-xs text-white/80 mt-0.5">全站资源免费分享，建议转存到自己的网盘防止失效</p>
                </div>
                <span class="ml-auto text-xs font-semibold px-3 py-1 rounded-full bg-white/15 backdrop-blur text-white shrink-0">
                  {{ quotaInfo.locked ? '🔒 已锁定' : `${resource.pans.length} 份可用网盘` }}
                </span>
              </div>

              <div class="p-5 sm:p-6">
                <div v-if="quotaInfo.locked" class="text-center py-8">
                  <div class="w-16 h-16 mx-auto rounded-2xl bg-gradient-to-br from-secondary-500 to-orange-500 text-white flex items-center justify-center text-3xl shadow-lg shadow-secondary-500/25">🔒</div>
                  <h3 class="mt-4 text-lg font-bold text-slate-800">下载链接已锁定</h3>
                  <p class="mt-2 text-sm text-slate-500 leading-relaxed">
                    免费观看次数已用完（已看 {{ quotaInfo.viewed }} 个）<br>
                    看 1 个激励视频广告即可解锁 <b class="text-secondary-600 font-bold">{{ quotaInfo.next_ad_grant }}</b> 次下载
                  </p>
                  <button @click="showAdModal"
                    class="mt-5 inline-flex items-center justify-center gap-2 px-6 py-3 rounded-xl bg-gradient-to-r from-secondary-500 to-orange-500 hover:from-secondary-600 hover:to-orange-600 text-white font-bold text-sm shadow-lg shadow-secondary-500/25 transition-all">
                    观看视频广告解锁
                  </button>
                </div>

                <div v-else class="grid grid-cols-1 md:grid-cols-2 gap-4">
                  <div v-for="(pan, i) in resource.pans" :key="i"
                    class="p-4 rounded-xl border border-slate-200/80 bg-slate-50/60 hover:bg-white hover:border-primary-200 transition-all flex flex-col justify-between gap-3">
                    <div class="flex items-center gap-3">
                      <PanIcon :name="pan.pan_type || pan.pan_name" :url="pan.url" :size="40" />
                      <div class="flex-1 min-w-0">
                        <div class="text-sm font-bold text-slate-800 truncate">{{ pan.pan_type || pan.pan_name || '高速网盘' }}</div>
                        <div class="text-[11px] text-emerald-600 font-medium">✓ 官方渠道 · 真实有效</div>
                      </div>
                    </div>

                    <div v-if="pan.code" class="px-3 py-2 rounded-lg bg-white border border-slate-200/70 flex items-center justify-between text-xs">
                      <span class="text-slate-400">提取码：<code class="text-primary-600 font-bold tracking-wider ml-1">{{ pan.code }}</code></span>
                      <button @click="copy(pan.code)" class="text-primary-600 hover:text-primary-700 font-medium">复制提取码</button>
                    </div>

                    <div class="grid grid-cols-2 gap-2">
                      <button @click.prevent="copy(pan.url)"
                        class="py-2.5 rounded-xl bg-white border border-slate-200 hover:border-primary-300 hover:text-primary-600 text-slate-700 text-xs sm:text-sm font-semibold flex items-center justify-center gap-1.5 transition-all">
                        复制链接
                      </button>
                      <a :href="pan.url" target="_blank" rel="noopener noreferrer"
                        class="group py-2.5 rounded-xl bg-gradient-to-r from-primary-500 to-indigo-500 hover:from-primary-600 hover:to-indigo-600 text-white text-xs sm:text-sm font-bold flex items-center justify-center gap-1.5 transition-all shadow-sm shadow-primary-500/25">
                        前往下载
                        <span class="group-hover:translate-x-0.5 transition-transform" aria-hidden="true">↗</span>
                      </a>
                    </div>
                  </div>
                </div>
              </div>
            </div>

            <!-- 上一篇 / 下一篇 -->
            <div class="card p-4 flex items-center justify-between gap-3">
              <router-link v-if="resource.prev?.id" :to="`/resource/${resource.prev.id}`" class="flex-1 min-w-0 group">
                <div class="text-xs text-slate-400 mb-1">← 上一篇</div>
                <div class="text-sm font-medium text-slate-700 group-hover:text-primary-600 line-clamp-1">{{ resource.prev.title }}</div>
              </router-link>
              <div v-else class="text-xs text-slate-300 flex-1 text-center">没有上一篇了</div>
              <div class="w-px h-10 bg-slate-200 shrink-0"></div>
              <router-link v-if="resource.next?.id" :to="`/resource/${resource.next.id}`" class="flex-1 min-w-0 group text-right">
                <div class="text-xs text-slate-400 mb-1">下一篇 →</div>
                <div class="text-sm font-medium text-slate-700 group-hover:text-primary-600 line-clamp-1">{{ resource.next.title }}</div>
              </router-link>
              <div v-else class="text-xs text-slate-300 flex-1 text-center">没有下一篇了</div>
            </div>

            <!-- 评论区 -->
            <section v-if="commentsEnabled" class="card p-5 sm:p-6">
              <h3 class="font-bold text-slate-800 mb-4 flex items-center gap-2">
                💬 资源评论 <span class="text-xs font-normal text-slate-400">({{ comments.length }})</span>
              </h3>
              <form @submit.prevent="submitComment" class="space-y-3">
                <textarea v-model="form.content" rows="3" maxlength="500"
                  class="w-full px-4 py-3 rounded-xl border border-slate-200 bg-slate-50/50 focus:bg-white focus:outline-none focus:ring-2 focus:ring-primary-500/20 focus:border-primary-400 text-sm resize-none transition-all"
                  placeholder="资源是否有效？或者有什么想交流的，欢迎留言反馈..." required></textarea>
                <div class="flex items-center justify-between gap-3 flex-wrap">
                  <input v-model="form.nickname" maxlength="30" required
                    class="flex-1 min-w-[160px] px-3.5 py-2 rounded-xl border border-slate-200 bg-slate-50/50 focus:bg-white text-sm focus:outline-none focus:ring-2 focus:ring-primary-500/20 focus:border-primary-400"
                    placeholder="你的昵称（必填）" />
                  <button type="submit" :disabled="submittingComment" class="btn-primary text-sm px-5">
                    {{ submittingComment ? '提交中...' : '发表评论' }}
                  </button>
                </div>
              </form>

              <div class="mt-6 space-y-3">
                <div v-for="c in comments" :key="c.id" class="p-4 rounded-xl bg-slate-50/80 border border-slate-100">
                  <div class="flex items-center gap-2 text-xs sm:text-sm">
                    <span class="font-bold text-slate-700">{{ c.nickname }}</span>
                    <span v-if="c.is_admin" class="px-1.5 py-0.5 rounded text-[10px] font-bold bg-secondary-50 text-secondary-600">管理员</span>
                    <span class="text-slate-400 text-xs">{{ formatRelativeTime(c.created_at) }}</span>
                  </div>
                  <p class="mt-2 text-sm text-slate-700 leading-relaxed whitespace-pre-line break-words">{{ c.content }}</p>
                </div>
                <div v-if="!comments.length" class="text-center text-sm text-slate-400 py-8">暂无评论，快来抢沙发吧</div>
              </div>
            </section>
          </section>

          <!-- 右侧 Sticky 吸附侧边栏 -->
          <aside class="w-full lg:w-80 shrink-0 space-y-5 lg:sticky lg:top-20">
            <div v-if="downloadEnabled" class="card overflow-hidden border-primary-100">
              <div class="bg-slate-900 text-white px-5 py-3.5 flex items-center justify-between">
                <div class="flex items-center gap-2">
                  <span class="w-2 h-2 rounded-full" :class="quotaInfo.locked ? 'bg-amber-400' : 'bg-emerald-400'"></span>
                  <span class="font-bold text-sm">快速下载通道</span>
                </div>
                <span class="text-[11px] text-slate-300">{{ quotaInfo.locked ? '已锁定' : `${resource.pans?.length || 0} 份网盘` }}</span>
              </div>

              <div class="p-5 space-y-4">
                <div v-if="quotaInfo.locked" class="text-center py-4">
                  <div class="text-3xl mb-2">🔒</div>
                  <p class="text-xs text-slate-500 leading-relaxed">免费次数已用完，看广告解锁 <b class="text-secondary-600">{{ quotaInfo.next_ad_grant }}</b> 次下载</p>
                  <button @click="showAdModal" class="mt-3 w-full py-2.5 rounded-xl bg-gradient-to-r from-secondary-500 to-orange-500 text-white text-xs font-bold shadow-sm hover:opacity-95 transition-opacity">
                    📺 观看广告解锁
                  </button>
                </div>

                <div v-else-if="resource.pans?.length" class="space-y-3.5">
                  <div v-for="(pan, i) in resource.pans" :key="i" class="p-3 rounded-xl bg-slate-50 border border-slate-200/60 space-y-2.5">
                    <div class="flex items-center gap-2">
                      <PanIcon :name="pan.pan_type || pan.pan_name" :url="pan.url" :size="28" />
                      <div class="flex-1 min-w-0">
                        <div class="text-xs font-bold text-slate-800 truncate">{{ pan.pan_type || pan.pan_name || '网盘' }}</div>
                        <div class="text-[11px] text-slate-400 truncate">{{ pan.url }}</div>
                      </div>
                    </div>
                    <div v-if="pan.code" class="flex items-center justify-between text-xs px-2 py-1 rounded bg-white border border-slate-100">
                      <span class="text-slate-400">提取码 <b class="text-primary-600 ml-1">{{ pan.code }}</b></span>
                      <button @click="copy(pan.code)" class="text-[11px] text-primary-500 hover:underline">复制</button>
                    </div>
                    <div class="flex gap-2">
                      <button @click.prevent="copy(pan.url)" class="flex-1 py-2 rounded-lg bg-white border border-slate-200 hover:border-primary-300 text-slate-700 text-xs font-semibold transition-colors">
                        复制链接
                      </button>
                      <a :href="pan.url" target="_blank" rel="noopener noreferrer" class="flex-[1.2] py-2 rounded-lg bg-primary-500 hover:bg-primary-600 text-white text-xs font-bold text-center transition-colors">
                        立即下载
                      </a>
                    </div>
                  </div>
                </div>
                <div v-else class="text-center text-sm text-slate-400 py-4">暂无下载地址</div>

                <div class="p-3 rounded-xl bg-slate-50 border border-slate-100 text-[11px] text-slate-500 leading-relaxed">
                  ℹ️ 提示：资源来自网络整理，若链接失效请在评论区反馈，如有侵权请联系站长 24 小时内删除。
                </div>
              </div>
            </div>

            <div class="card p-5">
              <div class="flex items-center justify-between pb-3 border-b border-slate-100 mb-3.5">
                <h3 class="font-bold text-slate-800 text-sm flex items-center gap-1.5">🔥 相关推荐</h3>
                <router-link :to="resource.category_id ? `/category/${resource.category_id}` : '/resources?sort=recommend'" class="text-xs text-primary-600 hover:underline">更多 →</router-link>
              </div>
              <div class="space-y-3">
                <router-link v-for="r in relatedResources" :key="r.id" :to="`/resource/${r.id}`" class="flex gap-2.5 group items-start">
                  <img v-if="r.cover" :src="r.cover" :alt="r.title" class="w-14 h-14 rounded-xl object-cover shrink-0 bg-slate-100" loading="lazy" />
                  <div v-else class="w-14 h-14 rounded-xl bg-gradient-to-br from-primary-100 to-indigo-100 flex items-center justify-center text-xl shrink-0">📦</div>
                  <div class="flex-1 min-w-0">
                    <h4 class="text-[13px] font-semibold text-slate-700 group-hover:text-primary-600 transition-colors line-clamp-2 leading-snug">{{ r.title }}</h4>
                    <div class="mt-1 text-[11px] text-slate-400">{{ formatViews(r.views) }} 次浏览</div>
                  </div>
                </router-link>
              </div>
            </div>
          </aside>
        </div>
      </template>
    </main>

    <!-- 激励视频广告弹窗 -->
    <Teleport to="body">
      <div v-if="adModalVisible" class="fixed inset-0 z-50 flex items-center justify-center bg-black/70 backdrop-blur-sm" @click.self="onBackdrop">
        <div class="relative w-full max-w-lg mx-4 bg-slate-900 rounded-2xl overflow-hidden shadow-2xl">
          <button v-if="adStage !== 'loading' && adStage !== 'mount'" @click="closeAdModal" aria-label="关闭广告窗口"
            class="absolute top-3 right-3 z-10 w-8 h-8 rounded-full bg-black/50 text-white hover:bg-black/70 flex items-center justify-center text-lg leading-none">×</button>

          <div class="relative aspect-video bg-black overflow-hidden">
            <div v-if="adStage === 'completed'" class="absolute inset-0 flex flex-col items-center justify-center text-white">
              <div class="w-20 h-20 rounded-full bg-emerald-500 flex items-center justify-center text-4xl">✓</div>
              <div class="mt-4 font-bold text-lg">观看完成！</div>
              <div class="mt-1 text-sm opacity-80">已为你解锁 +{{ lastGranted }} 次观看</div>
              <button @click="afterAd" class="mt-5 px-8 py-2.5 rounded-xl bg-white text-slate-900 font-bold text-sm hover:bg-slate-100 transition-colors">
                继续查看资源
              </button>
            </div>

            <div v-else-if="adStage === 'mount'" class="absolute inset-0">
              <div ref="adMount" class="w-full h-full"></div>
            </div>

            <div v-else-if="adStage === 'error'" class="absolute inset-0 flex flex-col items-center justify-center text-white px-6 text-center">
              <div class="w-16 h-16 rounded-full bg-rose-500 flex items-center justify-center text-3xl font-bold">!</div>
              <div class="mt-3 font-bold">广告播放失败</div>
              <div class="mt-1 text-xs opacity-70 leading-relaxed max-w-sm break-words">{{ adError }}</div>
              <div class="mt-4 flex gap-2">
                <button @click="startAd" class="px-5 py-2 rounded-full bg-white text-slate-900 font-bold text-sm hover:bg-slate-100">重新观看</button>
                <button @click="closeAdModal" class="px-5 py-2 rounded-full bg-white/20 text-white font-bold text-sm hover:bg-white/30">关闭</button>
              </div>
            </div>

            <div v-else-if="adStage === 'loading'" class="absolute inset-0 flex flex-col items-center justify-center text-white px-6 text-center">
              <div class="w-16 h-16 rounded-full border-4 border-white/30 border-t-white animate-spin"></div>
              <div class="mt-4 text-sm opacity-90">{{ adStatus }}</div>
              <div v-if="adTotal" class="mt-1 text-xs opacity-60">广告剩余 {{ adCountdown }} 秒</div>
              <div v-if="adTotal" class="w-48 h-1 mt-4 rounded-full bg-white/20 overflow-hidden">
                <div class="h-full bg-gradient-to-r from-secondary-500 to-orange-500 transition-all duration-1000" :style="{ width: ((adTotal - adCountdown) / adTotal * 100) + '%' }"></div>
              </div>
            </div>

            <div v-else class="absolute inset-0 flex flex-col items-center justify-center text-white">
              <svg class="w-20 h-20 opacity-50" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z"/></svg>
              <div class="mt-4 text-sm opacity-70">{{ adLabel }}</div>
              <button @click="startAd" class="mt-4 px-6 py-2 rounded-full bg-white text-slate-900 font-bold text-sm hover:bg-slate-100">
                ▶ 开始观看
              </button>
              <div class="mt-3 text-[11px] opacity-50">观看完成后可解锁额外配额</div>
            </div>
          </div>

          <div class="p-4 bg-slate-800 text-white flex items-center justify-between text-xs">
            <span class="opacity-60">📺 {{ adLabel }}</span>
            <span class="opacity-60">观看完成解锁 +{{ quotaInfo.next_ad_grant || 1 }} 次</span>
          </div>
        </div>
      </div>
    </Teleport>

    <Footer />
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch, nextTick } from 'vue'
import { useRoute } from 'vue-router'
import { ElMessage } from 'element-plus'
import Header from '@/components/Header.vue'
import Footer from '@/components/Footer.vue'
import CatIcon from '@/components/CatIcon.vue'
import PanIcon from '@/components/PanIcon.vue'
import api from '@/api'
import { createAdSession, playRewardedAd, completeRewardedAd, providerLabel } from '@/utils/rewardedAd'
import { formatRelativeTime, formatViews, copyText, sanitizeHtml, getCatTagColor, setPageMeta } from '@/utils/format'

const route = useRoute()
const resource = ref(null)
const loading = ref(true)
const submittingComment = ref(false)

const gallery = computed(() => {
  if (!resource.value) return []
  const arr = []
  if (resource.value.cover) arr.push(resource.value.cover)
  if (Array.isArray(resource.value.images)) arr.push(...resource.value.images)
  return arr
})

const safeContent = computed(() => sanitizeHtml(resource.value?.content || ''))

const comments = ref([])
const categories = ref([])
const adCards = ref([])
const hotResources = ref([])
const siteSettings = ref({})
const relatedResources = computed(() => (resource.value?.related?.length ? resource.value.related : hotResources.value))
const form = ref({ nickname: '', content: '' })
const commentsEnabled = computed(() => String(siteSettings.value.comment_status ?? '1') !== '0')
const downloadEnabled = computed(() => String(siteSettings.value.download_status ?? '1') !== '0')

const quotaInfo = ref({ enabled: false, remaining: -1, total: -1, viewed: 0, ad_count: 0, next_ad_grant: 5, locked: false })
const quotaBanner = computed(() => {
  if (!quotaInfo.value.enabled || quotaInfo.value.remaining === -1) return null
  return quotaInfo.value
})

const adModalVisible = ref(false)
const adStage = ref('idle')
const adStatus = ref('')
const adError = ref('')
const adLabel = ref('激励视频广告')
const adCountdown = ref(0)
const adTotal = ref(0)
const lastGranted = ref(0)
const adMount = ref(null)

function showAdModal() {
  adModalVisible.value = true
  adStage.value = 'idle'
  adStatus.value = ''
  adError.value = ''
  adCountdown.value = 0
  adTotal.value = 0
}

function closeAdModal() {
  if (adStage.value === 'loading' || adStage.value === 'mount') return
  adModalVisible.value = false
  adStage.value = 'idle'
}

function onBackdrop() {
  closeAdModal()
}

async function startAd() {
  adError.value = ''
  adStatus.value = '正在创建广告会话…'
  adCountdown.value = 0
  adTotal.value = 0
  adStage.value = 'loading'
  try {
    const session = await createAdSession()
    if (!session.enabled) {
      adModalVisible.value = false
      ElMessage.warning('当前未开启访问限制，无需观看广告')
      return
    }
    adLabel.value = providerLabel(session.provider, false)
    if (session.provider === 'custom' || session.provider === 'direct_video') adStage.value = 'mount'
    await nextTick()
    const result = await playRewardedAd(session, {
      mountEl: adMount.value,
      onStatus: msg => { adStatus.value = msg },
      onTick: (left, total) => { adCountdown.value = left; adTotal.value = total }
    })
    if (result.simulated && session.provider !== 'simulation') {
      adLabel.value = providerLabel(session.provider, true)
    }
    const grant = await completeRewardedAd(session.session_id)
    lastGranted.value = grant.granted || 0
    quotaInfo.value.enabled = true
    quotaInfo.value.remaining = grant.remaining
    quotaInfo.value.ad_count = grant.ad_count
    adStage.value = 'completed'
  } catch (e) {
    adError.value = e.message || '广告播放失败'
    adStage.value = 'error'
  }
}

async function afterAd() {
  adModalVisible.value = false
  adStage.value = 'idle'
  if (lastGranted.value > 0) {
    ElMessage.success(`成功解锁 +${lastGranted.value} 次观看！`)
    lastGranted.value = 0
    await load()
  }
}

async function load() {
  loading.value = true
  try {
    const data = await api.get(`/resources/${route.params.id}`)
    resource.value = data
    comments.value = data.comments || []
    setPageMeta(`${data.title} - 静叙集录`, data.summary || data.title)
    if (data._quota && data._quota.enabled) {
      quotaInfo.value = data._quota
    } else {
      quotaInfo.value = { enabled: false, remaining: -1, total: -1, viewed: 0, ad_count: 0, next_ad_grant: 5, locked: false }
    }
  } catch (e) {
    if (e.status === 403 && e.quota) {
      quotaInfo.value = e.quota
      resource.value = null
    } else {
      resource.value = null
      console.error(e)
    }
  }
  loading.value = false
}

async function loadSidebar() {
  try {
    const [c, cards, hot, site] = await Promise.all([
      api.get('/categories'),
      api.get('/ad-cards'),
      api.get('/resources/hot?limit=5'),
      api.get('/settings/public')
    ])
    categories.value = c || []
    adCards.value = cards || []
    hotResources.value = hot || []
    const s = (site && site.settings) || {}
    siteSettings.value = s
    adLabel.value = providerLabel(s.ad_provider || 'simulation', false)
  } catch (e) {}
}

async function submitComment() {
  if (!form.value.nickname.trim() || !form.value.content.trim()) {
    return ElMessage.warning('请填写昵称和评论内容')
  }
  submittingComment.value = true
  try {
    const res = await api.post('/comments', { resource_id: resource.value.id, ...form.value })
    if (res.needReview) {
      ElMessage.success('留言成功，等待审核')
    } else {
      ElMessage.success('留言成功')
      comments.value = await api.get(`/comments?resource_id=${route.params.id}`) || []
    }
    form.value.content = ''
  } catch (e) {
    ElMessage.error(e.message || '评论提交失败')
  } finally {
    submittingComment.value = false
  }
}

async function copy(text) {
  const ok = await copyText(text)
  if (ok) ElMessage.success('已复制到剪贴板')
  else ElMessage.warning('复制失败，请手动选中复制')
}

onMounted(() => {
  load()
  loadSidebar()
})

watch(() => route.params.id, () => {
  load()
})
</script>
