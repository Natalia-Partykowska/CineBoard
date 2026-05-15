.PHONY: project test test-unit test-snapshot test-ui clean

SIM ?= AA66C2ED-92DF-49F5-BB32-9ECD211740F3

# Regenerate Xcode project + downgrade objectVersion to one Xcode 15.4 reads.
# (xcodegen 2.45 always emits objectVersion 77 which only Xcode 16+ opens.)
project:
	xcodegen generate
	sed -i '' 's/objectVersion = 77;/objectVersion = 60;/' CineBoard.xcodeproj/project.pbxproj

test: test-unit test-snapshot test-ui

test-unit:
	xcodebuild test -scheme CineBoard \
		-destination "platform=iOS Simulator,id=$(SIM)" \
		-only-testing:CineBoardTests

test-snapshot:
	xcodebuild test -scheme CineBoard \
		-destination "platform=iOS Simulator,id=$(SIM)" \
		-only-testing:CineBoardSnapshotTests

test-ui:
	xcodebuild test -scheme CineBoard \
		-destination "platform=iOS Simulator,id=$(SIM)" \
		-only-testing:CineBoardUITests

clean:
	rm -rf ~/Library/Developer/Xcode/DerivedData/CineBoard-*
