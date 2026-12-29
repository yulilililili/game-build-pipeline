pipeline {
  agent any

  stages {
    stage('Checkout') {
      steps {
        echo '阶段 1：确认拉下来的代码版本'
        bat 'git log --oneline -1'
      }
    }

    stage('Asset Check') {
      steps {
        echo '阶段 2：运行资源规范检查'
        bat 'D:\\Git\\usr\\bin\\bash.exe scripts/check_assets.sh Assets_ok 1'
      }
    }

    stage('Unity Build'){
      steps{
        echo '阶段 3：Unity 命令行出包'
        bat 'D:\\Git\\usr\\bin\\bash.exe scripts/unity_build.sh C:/Users/ly/WorkBuddy/2026-12-25-16-12-23/game-build-pipeline'
      }
    }
  }

  post {
    always {
      archiveArtifacts artifacts: 'reports/asset_check_report.txt', allowEmptyArchive: true
    }
    success { echo '结果：流水线全部通过（资源检查 + Unity 出包）' }
    failure { echo '结果：构建被阻断，Console Output 确认 stage 失败；资源检查看第一个 [ERROR]，Unity 出包看退出码与 build.log' }
  }
}
