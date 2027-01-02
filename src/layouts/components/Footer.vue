<template>
  <div class="h-100 d-flex align-center justify-md-space-between justify-center">
    <!-- 👉 Footer: left content -->
    <span class="d-flex align-center">
      {{ new Date().getFullYear() }}
      Made With
      <v-icon
        icon="ri-heart-line"
        color="error"
        size="1.25rem"
        class="mx-1"
      />
      By <a
        href="https://github.com/QEStudio"
        target="_blank"
        rel="noopener noreferrer"
        class="text-primary ms-1"
      >QEStudio</a>
    </span>
    <!-- 👉 Footer: right content -->
    <span class="d-md-flex gap-x-4 text-primary d-none">
      <a
        href="https://github.com/the-shop/mitnc/blob/main/LICENSE"
        target="_blank"
        rel="noopener noreferrer"
      >MITNC-1.0</a>
      <a
        href="#"
        @click.prevent="window.dispatchEvent(new Event('open-docs-dialog'))"
      >文档</a>
      <a
        href="https://github.com/QEStudio/dst-management-platform-api"
        target="noopener noreferrer"
      >GitHub</a>
    </span>
  </div>
</template>
