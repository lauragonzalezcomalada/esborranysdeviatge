<script setup lang="ts">
const supabase = useSupabaseClient()
const localePath = useLocalePath()

const loading = ref(false)
const email = ref('')
const password = ref('')
const handleSignup = async () => {
  try {
    loading.value = true
    const { error } = await supabase.auth.signUp({
      email: email.value,
      password: password.value
    })
    if (error) throw error
    navigateTo(localePath('/'))
  } catch (error) {
    const authError = error as { error_description?: string; message?: string }
    alert(authError.error_description || authError.message)
    console.error(error)
  } finally {
    loading.value = false
  }
}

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
  <div
    class="h-screen w-full flex items-center justify-center overflow-visible"
    @click="() => navigateTo(localePath('/'))"
  >
    <DotGrid
      class="pointer-events-none"
      :base-color="dotBase"
      :active-color="dotActive"
      :dot-size="2"
      :gap="10"
      :style="{ position: 'absolute', inset: '0' }"
      :opacity="0.5"
      :shock-strength="0"
    />

    <div
      class="relative z-10 flex items-center justify-center w-[120vw] md:w-[40vw] aspect-square shrink-0 rounded-full bg-(--ui-text) text-(--ui-text-contrast)"
      @click.stop
    >
      <div class="flex flex-col gap-8 p-20">
        <span class="text-3xl md:text-4xl font-bold tracking-tight">
          {{ $t('auth.signupTitle') }}
        </span>

        <UForm class="flex flex-col gap-2" @submit.prevent="handleSignup">
          <UFormField
            :label="$t('common.email')"
            :ui="{ label: 'text-(--ui-text-contrast) text-lg tracking-tight' }"
          >
            <UInput
              v-model="email"
              type="email"
              :placeholder="$t('common.emailPlaceholder')"
              class="w-full"
            />
          </UFormField>
          <UFormField
            :label="$t('common.password')"
            :ui="{ label: 'text-(--ui-text-contrast) text-lg tracking-tight' }"
          >
            <UInput
              v-model="password"
              type="password"
              :placeholder="$t('common.passwordPlaceholder')"
              class="w-full"
            />
          </UFormField>
          <UButton
            type="submit"
            :disabled="password == null || password == '' || email == null || email == ''"
            class="w-fit mx-auto mt-8 bg-(--app-fg) text-(--ui-text-contrast) text-2xl font-semibold tracking-tighter hover:bg-(--ui-text-contrast)/80 rounded-full px-10"
          >
            {{ $t('auth.sendConfirmation') }}
          </UButton>
        </UForm>
      </div>
    </div>
  </div>
</template>
