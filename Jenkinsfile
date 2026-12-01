pipeline {
    agent any

    options {
        timestamps()
        timeout(time: 30, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '20'))
        // A new push to a PR (for example, rebasing a stacked PR after its base
        // merges) aborts that PR's running or queued build. Stale builds for
        // replaced commits no longer pile up in the queue and block merges.
        disableConcurrentBuilds(abortPrevious: true)
    }

    environment {
        DERIVED_DATA  = "${WORKSPACE}/build/DerivedData"
        RESULT_BUNDLE = "${WORKSPACE}/build/TestResults.xcresult"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Tool versions') {
            steps {
                sh '''
                    xcodebuild -version
                    xcrun simctl list runtimes
                '''
            }
        }

        stage('Test') {
            steps {
                // xcodebuild refuses to write a result bundle that already exists
                sh 'rm -rf "$RESULT_BUNDLE" "$RESULT_BUNDLE.zip"'
                // Boot the simulator and wait until it is fully up; launching the
                // test host on a half-booted simulator fails with RequestDenied
                sh 'xcrun simctl bootstatus "iPhone 17 Pro" -b'
                sh '''
                    xcodebuild test \
                        -project GlassesFinder.xcodeproj \
                        -scheme GlassesFinder \
                        -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
                        -derivedDataPath "$DERIVED_DATA" \
                        -resultBundlePath "$RESULT_BUNDLE" \
                        -parallel-testing-enabled NO \
                        -skip-testing:GlassesFinderUITests \
                        CODE_SIGNING_ALLOWED=NO
                '''
            }
        }
    }

    post {
        always {
            // .xcresult is a directory; zip it so it archives as one file
            sh '''
                if [ -d "$RESULT_BUNDLE" ]; then
                    cd "$(dirname "$RESULT_BUNDLE")"
                    zip -qr "$(basename "$RESULT_BUNDLE").zip" "$(basename "$RESULT_BUNDLE")"
                fi
            '''
            archiveArtifacts artifacts: 'build/TestResults.xcresult.zip', allowEmptyArchive: true
        }
    }
}
