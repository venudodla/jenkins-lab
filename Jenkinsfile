pipeline {

  agent none                                  // WHERE: no machine at the top; each stage chooses

  options {                                   // HOW: safety limits
    timeout(time: 30, unit: 'MINUTES')        // Kill the run after 30 minutes
    timestamps()                              // Timestamps in the log
    buildDiscarder(logRotator(numToKeepStr: '10'))   // Keep the last 10 builds
    disableConcurrentBuilds()                 // One build at a time
  }

  environment {                               // Variables for all stages
    APP_NAME    = 'hello-app'                 // Fixed app name
    APP_VERSION = "1.0.${env.BUILD_NUMBER}"   // Version changes every build
  }

  parameters {                                // Inputs a user can give
    choice(name: 'ENV', choices: ['uat', 'prod'], description: 'Target environment')   // Dropdown
    booleanParam(name: 'RUN_TESTS', defaultValue: true, description: 'Run unit tests?') // Tick box
  }

  triggers {                                  // WHEN it starts by itself
    githubPush()                              // Instantly on every push (webhook)
    pollSCM('H/30 * * * *')                   // Slow safety net: check Git every ~30 minutes
    cron('TZ=Asia/Kolkata\nH 2 * * *')        // Nightly around 2 AM IST
  }

  stages {

    stage('Info') {                           // Show what started this build
      agent { label 'linux' }                 // Run on the linux agent
      steps {
        echo "Build cause: ${currentBuild.getBuildCauses()}"     // Who or what started it
        echo "Building ${APP_NAME} ${APP_VERSION} for ${params.ENV}"   // Show the settings
        sh 'hostname; date'                   // Show the machine and time
      }
    }

    stage('Build') {                          // Build the package
      agent { label 'linux' }                 // Run on the linux agent
      tools { maven 'maven3' }                // Jenkins installs Maven on this agent for this stage
      steps {
        sh 'mvn -version'                     // Prove Maven is available
        sh 'bash scripts/build.sh'            // Run your build script from the repo
        stash name: 'pkg', includes: 'dist/*.tar.gz'   // Save the package for later stages
      }
      post {                                  // Stage-level post
        success { echo 'Build stage OK' }     // Message when this stage passes
        failure { echo 'Build stage FAILED' } // Message when this stage fails
      }
    }

    stage('Checks') {                         // Three checks together
      failFast true                           // One failure stops the others
      parallel {                              // Run these inner stages at the same time
        stage('Lint') {                       // Check 1
          agent { label 'linux' }
          steps { sh 'echo lint ok' }         // Pretend lint
        }
        stage('Unit tests') {                 // Check 2
          agent { label 'linux' }
          when { expression { params.RUN_TESTS } }     // Only if the tick box is on
          steps { sh 'bash scripts/test.sh' } // Run your test script
        }
        stage('Security scan') {              // Check 3
          agent { label 'linux' }
          steps { sh 'echo scan ok' }         // Pretend scan
        }
      }
    }

    stage('Nightly report') {                 // Runs only for the cron build
      agent { label 'linux' }
      when { triggeredBy 'TimerTrigger' }     // True only when the timer started the build
      steps { sh 'echo "nightly report: $(date)"' }   // Pretend report
    }

    stage('Archive') {                        // Keep the package (not for the nightly run)
      agent { label 'linux' }
      when { not { triggeredBy 'TimerTrigger' } }     // Skip for the timer build
      steps {
        unstash 'pkg'                         // Restore the saved package
        archiveArtifacts artifacts: 'dist/*.tar.gz', fingerprint: true   // Store it on the build page
      }
    }

    stage('Approval') {                       // Human approval for PROD
      when {                                  // Run only if both conditions are true
        allOf {
          expression { params.ENV == 'prod' }             // Target is PROD
          not { triggeredBy 'TimerTrigger' }              // And it was not the nightly run
        }
      }
      steps {                                 // No agent: waiting holds no executor
        timeout(time: 30, unit: 'MINUTES') {              // Give up after 30 minutes
          input message: "Deploy ${APP_VERSION} to PROD?", ok: 'Deploy'   // Pause for Proceed or Abort
        }
      }
    }

    stage('Deploy') {                         // Use the package
      agent { label 'linux' }
      when { not { triggeredBy 'TimerTrigger' } }         // Skip for the nightly run
      environment { DEPLOY_ENV = "${params.ENV}" }        // Stage-level variable
      steps {
        unstash 'pkg'                         // Restore the package
        sh 'ls -l dist'                       // Prove it is here
        sh 'echo "Deploying $APP_VERSION to $DEPLOY_ENV"' // Pretend to deploy
      }
    }
  }

  post {                                      // AFTER everything (no workspace: agent none)
    always  { echo "Finished: ${currentBuild.currentResult}" }   // Always print the result
    success { echo "OK: ${APP_VERSION} -> ${params.ENV}" }       // On success
    failure { echo 'Pipeline FAILED' }        // On failure
  }
}
