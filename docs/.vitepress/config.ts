import { defineConfig } from 'vitepress'

export default defineConfig({
  title: 'GitHub Copilot カスタマイズ ハンズオン — Terraform 編',
  description: 'Azure リソースの Terraform 管理を題材に、GitHub Copilot の各カスタマイズ手法を体験するハンズオン資料',
  lang: 'ja-JP',
  lastUpdated: true,

  themeConfig: {
    nav: [
      { text: 'ホーム', link: '/' },
      { text: 'ハンズオン', link: '/0-introduction' }
    ],

    sidebar: [
      {
        text: 'ハンズオン',
        items: [
          { text: '00. イントロダクション', link: '/0-introduction' },
          { text: '01. Agent Mode で骨格を生成', link: '/1-agent-mode' },
          { text: '02. Custom Instructions', link: '/2-custom-instructions' },
          { text: '03. File-based Instructions', link: '/3-file-based-instructions' },
          { text: '04. Prompt Files', link: '/4-prompt-files' },
          { text: '05. Agent Skills', link: '/5-agent-skills' },
          { text: '06. Custom Agents', link: '/6-custom-agents' },
          { text: '07. MCP', link: '/7-mcp' },
          { text: '08. Hooks', link: '/8-hooks' },
          { text: '09. まとめ', link: '/9-summary' }
        ]
      },
      {
        text: '付録 (Appendix)',
        collapsed: true,
        items: [
          { text: 'Plan モード', link: '/appendix-plan' },
          { text: 'CI/CD ワークフロー', link: '/appendix-ci-cd' },
          { text: 'Agent Plugins', link: '/appendix-agent-plugins' },
          { text: 'Spec-Driven Development', link: '/appendix-spec-driven-dev' }
        ]
      }
    ],

    outline: {
      level: [2, 3],
      label: '目次'
    },

    footer: {
      message: '© 2026 Microsoft Japan Co., Ltd. All rights reserved.',
    },

    docFooter: {
      prev: '前のページ',
      next: '次のページ'
    },

    lastUpdated: {
      text: '最終更新'
    }
  }
})
