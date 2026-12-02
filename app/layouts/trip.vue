<script setup lang="ts">
const route = useRoute()
const navTripId = computed(() => String(route.params.slug ?? ''))

const {
  tripId,
  trip,
  editMode,
  canBeEdited,
  isOwner,
  editOpen,
  draftName,
  draftDescription,
  draftStart,
  pageError,
  loadedId,
  planning,
  refreshTrip,
  openEditor,
  saveTripDetails,
  removeTrip
} = useTripShell()

const { t } = useI18n()

watch(
  [planning, canBeEdited],
  ([isPlanning, allowed], previous) => {
    if (!allowed) {
      editMode.value = false
      editOpen.value = false
      return
    }
    if (isPlanning) {
      editMode.value = true
      return
    }
    if (previous?.[0]) {
      editMode.value = false
    }
  },
  { immediate: true }
)

watch(
  tripId,
  async (id) => {
    if (loadedId.value === id && trip.value) {
      return
    }
    trip.value = null
    editOpen.value = false
    pageError.value = ''
    loadedId.value = ''
    if (!planning.value) {
      editMode.value = false
    }
    if (!id) {
      return
    }
    try {
      await refreshTrip(id)
      loadedId.value = id
    } catch (error) {
      pageError.value = error instanceof Error ? error.message : t('errors.loadTrip')
    }
  },
  { immediate: true }
)

const colorMode = useColorMode()
const dotBase = ref('#343b36')
const dotActive = ref('#ffffff')

function readDotColors() {
  const styles = getComputedStyle(document.documentElement)
  const base = styles.getPropertyValue('--ui-text').trim()
  const active = styles.getPropertyValue('--ui-bg-elevated').trim()
  if (/^#(?:[0-9a-f]{3}|[0-9a-f]{6})$/i.test(base)) dotBase.value = base
  if (/^#(?:[0-9a-f]{3}|[0-9a-f]{6})$/i.test(active)) dotActive.value = active
}

watch(
  () => colorMode.value,
  () => nextTick(readDotColors)
)

onMounted(() => {
  readDotColors()
})
</script>

<template>
  <div class="relative isolate flex h-dvh flex-col overflow-hidden bg-(--app-bg)">
    <DotGrid
      class="pointer-events-none"
      :base-color="dotBase"
      :active-color="dotActive"
      :dot-size="2"
      :gap="10"
      :style="{ position: 'absolute', inset: '0', zIndex: -1 }"
      :opacity="0.3"
      :shock-strength="0"
    />
    <div class="z-30 shrink-0 md:h-0 0">
      <div
        class="mx-auto flex w-full max-w-lg flex-col md:gap-3 px-4 pt-3 md:pb-2 pb-1 md:pointer-events-none md:block md:max-w-none md:p-0"
      >
        <div class="pointer-events-auto md:hidden">
          <TripHeader v-if="trip" :trip="trip" :edit-mode="editMode" @edit="openEditor" />
          <p v-if="pageError" class="pointer-events-auto mt-2 max-w-xs text-xs text-red-300">
            {{ pageError }}
          </p>
        </div>

        <div
          class="pointer-events-auto relative mx-auto flex w-full max-w-full flex-wrap items-center justify-center gap-2 md:fixed md:top-8 md:left-1/2 md:block md:w-fit md:-translate-x-1/2"
        >
          <div class="flex shrink-0 items-center gap-2 md:absolute md:top-0 md:right-full md:mr-2">
            <LocaleSwitch mobile-side="bottom" />
            <ColorModeSelect mobile-side="bottom" />
          </div>
          <nav
            :aria-label="t('nav.trip')"
            class="flex max-w-full flex-wrap items-center justify-center gap-x-4 gap-y-1 rounded-3xl border border-(--ui-border)/10 bg-white/40 px-4 py-1.5 text-sm shadow-[0_8px_32px_color-mix(in_srgb,var(--glass-shadow)_24%,transparent)] backdrop-blur-2xl md:max-w-none md:flex-nowrap md:gap-10 md:px-6 md:py-2 md:text-base"
          >
            <NuxtLink
              :to="`/trip/${navTripId}`"
              class="font-bold tracking-tighter hover:underline"
              exact-active-class="underline"
            >
              {{ t('nav.itinerary') }}
            </NuxtLink>
            <NuxtLink
              :to="`/trip/${navTripId}/planning`"
              class="font-bold tracking-tighter hover:underline"
              exact-active-class="underline"
            >
              {{ t('nav.planning') }}
            </NuxtLink>
            <NuxtLink
              :to="`/trip/${navTripId}/resources`"
              class="font-bold tracking-tighter hover:underline"
              exact-active-class="underline"
            >
              {{ t('nav.resources') }}
            </NuxtLink>
            <NuxtLink
              :to="`/trip/${navTripId}/lists`"
              class="font-bold tracking-tighter hover:underline"
              exact-active-class="underline"
            >
              {{ t('nav.lists') }}
            </NuxtLink>
          </nav>
        </div>
      </div>
    </div>

    <div class="relative min-h-0 flex-1 overflow-y-auto">
      <div class="relative h-full min-h-0">
        <div class="absolute top-0 left-0 z-20 hidden p-8 md:block">
          <TripHeader v-if="trip" :trip="trip" :edit-mode="editMode" @edit="openEditor" />

          <p v-if="pageError" class="mt-2 max-w-xs text-xs text-red-300">
            {{ pageError }}
          </p>
        </div>

        <slot />
      </div>
    </div>
    <UModal
      v-model:open="editOpen"
      :title="t('trip.edit')"
      :ui="{
        title: 'text-(--ui-text-contrast) tracking-tight',
        content: ' bg-(--ui-text)',
        close: 'text-(--ui-text-contrast) hover:bg-(--ui-text-contrast)/10'
      }"
    >
      <template #body>
        <UForm id="edit-trip-form" class="flex flex-col gap-3" :on-submit="saveTripDetails">
          <UFormField
            :label="t('common.name')"
            required
            :ui="{ label: 'font-semibold text-(--ui-text-contrast)' }"
          >
            <UInput
              v-model="draftName"
              required
              class="w-full"
              :ui="{
                base: 'placeholder:text-(--ui-text-contrast) text-(--ui-text-contrast)'
              }"
            />
          </UFormField>
          <UFormField
            :label="t('common.description')"
            :ui="{ label: 'font-semibold text-(--ui-text-contrast)' }"
          >
            <UTextarea
              v-model="draftDescription"
              :rows="3"
              class="w-full"
              :ui="{
                base: 'placeholder:text-(--ui-text-contrast) text-(--ui-text-contrast)'
              }"
            />
          </UFormField>
          <UFormField
            :label="t('common.start')"
            :ui="{ label: 'font-semibold text-(--ui-text-contrast)' }"
          >
            <UInput
              v-model="draftStart"
              type="date"
              class="w-full"
              :ui="{
                base: 'placeholder:text-(--ui-text-contrast) text-(--ui-text-contrast)'
              }"
            />
          </UFormField>
        </UForm>
      </template>
      <template #footer>
        <div class="flex w-full justify-end gap-4">
          <UButton
            v-if="isOwner"
            icon="i-lucide-trash"
            variant="link"
            class="font-bold text-(--ui-bg-elevated)"
            @click="removeTrip"
          >
            {{ t('trip.delete') }}
          </UButton>
          <UButton type="submit" form="edit-trip-form">
            {{ t('common.save') }}
          </UButton>
        </div>
      </template>
    </UModal>
  </div>
</template>
