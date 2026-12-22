//
//  Copyright 2024, Jamf
//

@testable import Jamf_Sync
import XCTest

final class DistributionPointTests: XCTestCase {
    let mockFileManager = MockFileManager()
    var dp: DistributionPoint!
    var observer: NSObjectProtocol?
    var logMessages: [LogMessage] = []

    override func setUpWithError() throws {
        dp = DistributionPoint(name: "--", id: DataModel.noSelection, fileManager: mockFileManager)
        observer = NotificationCenter.default.addObserver(forName: NSNotification.Name(LogManager.logMessageNotification), object: nil, queue: .main, using: { [weak self] notification in
            if let logMessage = notification.object as? LogMessage {
                self?.logMessages.append(logMessage)
            }
        })
    }

    override func tearDownWithError() throws {
        if let observer {
            NotificationCenter.default.removeObserver(observer)
            self.observer = nil
        }
    }

    // MARK: - initialization tests

    func test_initWithId() throws {
        // Given the dp initialization in setUpWithError

        // Then
        XCTAssertEqual(dp.name, "--")
        XCTAssertEqual(dp.id, DataModel.noSelection)
        XCTAssertEqual(dp.fileManager, mockFileManager)
    }

    func test_initWithoutId() throws {
        // Given
        let testDp = DistributionPoint(name: "Lame Dp")

        // Then
        XCTAssertEqual(testDp.name, "Lame Dp")
        XCTAssertNotEqual(testDp.id, DataModel.noSelection)
        XCTAssertEqual(testDp.fileManager, FileManager.default)
    }

    // MARK: - prepareDp tests

    func test_prepareDp() throws {
        // Given
        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await dp.prepareDp()

            expectationCompleted.fulfill()
        }
        // Then (For this type of DP, nothing happens, but need to make sure it returns without error.)
        wait(for: [expectationCompleted], timeout: 5)
    }

    // MARK: - cleanupDp tests

    func test_cleanupDp() throws {
        // Given
        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await dp.cleanupDp()

            expectationCompleted.fulfill()
        }
        // Then (For this type of DP, nothing happens, but need to make sure it returns without error.)
        wait(for: [expectationCompleted], timeout: 5)
    }

    // MARK: - retrieveFileList tests

    func test_retrieveFileList_happyPath() throws {
        // Given
        let expectationCompleted = XCTestExpectation()
        Task {
            do {
                // When
                try await dp.retrieveFileList()

                // Then
                XCTFail("It should have thrown an exception")
            } catch DistributionPointError.programError {
                // All is well
            }
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)
    }

    // MARK: - needsToPromptForPassword tests

    func test_needsToPromptForPassword() throws {
        // When
        let result = dp.needsToPromptForPassword()

        // Then
        XCTAssertFalse(result)
    }

    // MARK: - cancel tests

    func test_cancel() throws {
        // Given
        let destinationDp = MockDistributionPoint(name: "TestDestinationdp", fileManager: mockFileManager)
        dp.inProgressDstDp = destinationDp

        // When
        dp.cancel()

        // Then
        XCTAssertTrue(dp.isCanceled)
        XCTAssertTrue(destinationDp.isCanceled)
    }

    // MARK: - downloadFile tests

    func test_downloadFile() throws {
        // Given
        let fileName = "fileName"
        let fileUrl = URL(fileURLWithPath: "/Source/Path/\(fileName)")
        let dpFile = DpFile(name: fileName, fileUrl: fileUrl, size: Int64(123456), checksums: nil)
        let synchronizationProgress = SynchronizationProgress()
        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            let result = try await dp.downloadFile(file: dpFile, progress: synchronizationProgress)

            // Then
            XCTAssertNil(result)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)
    }

    // MARK: - transferFile tests

    func test_transferFile_happyPath() throws {
        // Given
        let fileName = "fileName"
        let srcFileUrl = URL(fileURLWithPath: "/Source/Path/\(fileName)")
        let srcFile = DpFile(name: fileName, fileUrl: srcFileUrl, size: Int64(123456), checksums: nil)
        let synchronizationProgress = SynchronizationProgress()
        let expectationCompleted = XCTestExpectation()
        Task {
            do {
                // When
                try await dp.transferFile(srcFile: srcFile, moveFrom: nil, progress: synchronizationProgress)

                // Then
                XCTFail("It should have thrown an exception")
            } catch DistributionPointError.programError {
                // All is well
            }
            expectationCompleted.fulfill()
        }
    }

    // MARK: - deleteFile tests

    func test_deleteFile()  throws {
        // Given
        let fileName = "fileName"
        let fileUrl = URL(fileURLWithPath: "/Source/Path/\(fileName)")
        let dpFile = DpFile(name: fileName, fileUrl: fileUrl, size: Int64(123456), checksums: nil)
        let synchronizationProgress = SynchronizationProgress()
        let expectationCompleted = XCTestExpectation()
        Task {
            do {
                // When
                try await dp.deleteFile(file: dpFile, progress: synchronizationProgress)

                // Then
                XCTFail("It should have thrown an exception")
            } catch DistributionPointError.programError {
                // All is well
            }
            expectationCompleted.fulfill()
        }
    }

    // MARK: - selectionName tests

    func test_selectionName_noSelection() throws {
        // Given

        // When
        let result = dp.selectionName()

        // Then
        XCTAssertEqual(result, "--")
    }

    // MARK: - calculateTotalTransferSize tests

    func test_calculateTotalTransferSize_withFiles() throws {
        // Given
        let fileName = "fileName"
        let fileUrl = URL(fileURLWithPath: "/Source/Path/\(fileName)")
        let dpFile1 = DpFile(name: fileName, fileUrl: fileUrl, size: Int64(123), checksums: nil)
        let dpFile2 = DpFile(name: fileName, fileUrl: fileUrl, size: Int64(456), checksums: nil)
        let dpFile3 = DpFile(name: fileName, fileUrl: fileUrl, size: Int64(123456), checksums: nil)
        let filesToSync = [dpFile1, dpFile2, dpFile3]

        // When
        let result = dp.calculateTotalTransferSize(filesToSync: filesToSync)

        // Then
        XCTAssertEqual(result, 124035)
    }

    func test_calculateTotalTransferSize_noFiles() throws {
        // Given
        let filesToSync: [DpFile] = []

        // When
        let result = dp.calculateTotalTransferSize(filesToSync: filesToSync)

        // Then
        XCTAssertEqual(result, 0)
    }

    // MARK: - copyFiles tests

    func test_copyFiles_withNoFiles() throws {
        // Given
        let selectedItems: [DpFile] = []
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: selectedItems, dstDp: dstDp, jamfProInstance: nil, forceSync: false, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNotNil(findLogMessage(messageString: "Finished synchronizing from TestSrcDp (local) to TestDstDp (local)"))
        XCTAssertEqual(synchronizationProgress.totalSize, 0)
        XCTAssertNil(synchronizationProgress.currentFileSizeTransferred)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 0)
    }

    func test_copyFiles_withSrcFilesAndNoSelection() throws {
        // Given
        let selectedItems: [DpFile] = []
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestSrcFiles(dp: srcDp)
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: selectedItems, dstDp: dstDp, jamfProInstance: nil, forceSync: false, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNotNil(findLogMessage(messageString: "Finished synchronizing from TestSrcDp (local) to TestDstDp (local)"))
        XCTAssertEqual(synchronizationProgress.totalSize, 23972245)
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 333333)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 23972245)
    }

    func test_copyFiles_withSrcFilesAndNoSelectionAndDownload() throws {
        // Given
        let selectedItems: [DpFile] = []
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        srcDp.willDownloadFiles = true
        addTestSrcFiles(dp: srcDp)
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: selectedItems, dstDp: dstDp, jamfProInstance: nil, forceSync: false, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNotNil(findLogMessage(messageString: "Finished synchronizing from TestSrcDp (local) to TestDstDp (local)"))
        XCTAssertEqual(synchronizationProgress.totalSize, 47944490)
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 333333)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 47944490)
    }

    func test_copyFiles_withSrcAndDstFilesAndNoSelection() throws {
        // Given
        let selectedItems: [DpFile] = []
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestSrcFiles(dp: srcDp)
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestDstFiles(dp: dstDp)
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: selectedItems, dstDp: dstDp, jamfProInstance: nil, forceSync: false, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNotNil(findLogMessage(messageString: "Finished synchronizing from TestSrcDp (local) to TestDstDp (local)"))
        XCTAssertEqual(synchronizationProgress.totalSize, 392000)
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 333333)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 392000)
    }

    func test_copyFiles_withSrcAndDstFilesAndNoSelectionForce() throws {
        // Given
        let selectedItems: [DpFile] = []
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestSrcFiles(dp: srcDp)
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestDstFiles(dp: dstDp)
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: selectedItems, dstDp: dstDp, jamfProInstance: nil, forceSync: true, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNotNil(findLogMessage(messageString: "Finished synchronizing from TestSrcDp (local) to TestDstDp (local)"))
        XCTAssertEqual(synchronizationProgress.totalSize, 23972245)
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 333333)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 23972245)
    }

    func test_copyFiles_withSrcAndDstFilesWithSelection() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestSrcFiles(dp: srcDp)
        let selectedItems: [DpFile] = [ srcDp.dpFiles.files[0], srcDp.dpFiles.files[3], srcDp.dpFiles.files[6]]
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestDstFiles(dp: dstDp)
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: selectedItems, dstDp: dstDp, jamfProInstance: nil, forceSync: false, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNotNil(findLogMessage(messageString: "Finished synchronizing from TestSrcDp (local) to TestDstDp (local)"))
        XCTAssertEqual(synchronizationProgress.totalSize, 388888)
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 333333)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 388888)
    }

    func test_copyFiles_withSrcAndDstFilesWithSelectionForce() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestSrcFiles(dp: srcDp)
        let selectedItems: [DpFile] = [ srcDp.dpFiles.files[0], srcDp.dpFiles.files[3], srcDp.dpFiles.files[6]]
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestDstFiles(dp: dstDp)
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: selectedItems, dstDp: dstDp, jamfProInstance: nil, forceSync: true, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNotNil(findLogMessage(messageString: "Finished synchronizing from TestSrcDp (local) to TestDstDp (local)"))
        XCTAssertEqual(synchronizationProgress.totalSize, 512344)
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 333333)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 512344)
    }

    func test_copyFiles_withSrcAndDstFilesWithSelectionOneFailed() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestSrcFiles(dp: srcDp)
        let selectedItems: [DpFile] = [ srcDp.dpFiles.files[0], srcDp.dpFiles.files[3], srcDp.dpFiles.files[6]]
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestDstFiles(dp: dstDp)
        dstDp.errors = [ nil, TestErrors.SomethingWentHaywire, nil] // For transferFile
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: selectedItems, dstDp: dstDp, jamfProInstance: nil, forceSync: false, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNotNil(findLogMessage(messageString: "Not all files were transferred from TestSrcDp (local) to TestDstDp (local)"))
        XCTAssertEqual(synchronizationProgress.totalSize, 388888)
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 0)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 55555)
    }

    func test_copyFiles_withSrcAndDstFilesWithSelectionAllFailed() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestSrcFiles(dp: srcDp)
        let selectedItems: [DpFile] = [ srcDp.dpFiles.files[0], srcDp.dpFiles.files[3], srcDp.dpFiles.files[6]]
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestDstFiles(dp: dstDp)
        dstDp.errors = [ TestErrors.SomethingWentHaywire, TestErrors.SomethingWentHaywire, TestErrors.SomethingWentHaywire] // For transferFile
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: selectedItems, dstDp: dstDp, jamfProInstance: nil, forceSync: false, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNotNil(findLogMessage(messageString: "No files were transferred from TestSrcDp (local) to TestDstDp (local)"))
        XCTAssertEqual(synchronizationProgress.totalSize, 388888)
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 0)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 0)
    }

    func test_copyFiles_withSrcAndDstFilesAndNoSelectionCancel() throws {
        // Given
        let selectedItems: [DpFile] = []
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestSrcFiles(dp: srcDp)
        srcDp.cancelSync = true
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestDstFiles(dp: dstDp)
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: selectedItems, dstDp: dstDp, jamfProInstance: nil, forceSync: false, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNotNil(findLogMessage(messageString: "Canceled synchronizing from TestSrcDp (local) to TestDstDp (local)"))
        XCTAssertEqual(synchronizationProgress.totalSize, 392000)
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 0)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 0)
    }

    func test_copyFiles_withSrcAndDstFilesAndNoSelectionWithJamfProInstance() throws {
        // Given
        let selectedItems: [DpFile] = []
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestSrcFiles(dp: srcDp)
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestDstFiles(dp: dstDp)
        let jamfProInstance = MockJamfProInstance()
        jamfProInstance.packages = packagesFromDpFiles(dpFiles: dstDp.dpFiles.files)

        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: selectedItems, dstDp: dstDp, jamfProInstance: jamfProInstance, forceSync: false, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNotNil(findLogMessage(messageString: "Finished synchronizing from TestSrcDp (local) to TestDstDp (local)"))
        XCTAssertEqual(synchronizationProgress.totalSize, 392000)
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 333333)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 392000)
        XCTAssertEqual(jamfProInstance.filesAdded.count, 1)
        XCTAssertEqual(jamfProInstance.packagesUpdated.count, 3)
    }

    func test_copyFiles_withSrcAndDstFilesAndNoSelectionForceWithJamfProInstance() throws {
        // Given
        let selectedItems: [DpFile] = []
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestSrcFiles(dp: srcDp)
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestDstFiles(dp: dstDp)
        let jamfProInstance = MockJamfProInstance()
        jamfProInstance.packages = packagesFromDpFiles(dpFiles: dstDp.dpFiles.files)
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: selectedItems, dstDp: dstDp, jamfProInstance: jamfProInstance, forceSync: true, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNotNil(findLogMessage(messageString: "Finished synchronizing from TestSrcDp (local) to TestDstDp (local)"))
        XCTAssertEqual(synchronizationProgress.totalSize, 23972245)
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 333333)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 23972245)
        XCTAssertEqual(jamfProInstance.filesAdded.count, 1)
        XCTAssertEqual(jamfProInstance.packagesUpdated.count, 6)
    }

    func test_copyFiles_withSrcAndDstFilesWithSelectionWithJamfProInstance() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestSrcFiles(dp: srcDp)
        let selectedItems: [DpFile] = [ srcDp.dpFiles.files[0], srcDp.dpFiles.files[3], srcDp.dpFiles.files[6]]
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestDstFiles(dp: dstDp)
        let jamfProInstance = MockJamfProInstance()
        jamfProInstance.packages = packagesFromDpFiles(dpFiles: dstDp.dpFiles.files)
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: selectedItems, dstDp: dstDp, jamfProInstance: jamfProInstance, forceSync: false, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNotNil(findLogMessage(messageString: "Finished synchronizing from TestSrcDp (local) to TestDstDp (local)"))
        XCTAssertEqual(synchronizationProgress.totalSize, 388888)
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 333333)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 388888)
        XCTAssertEqual(jamfProInstance.filesAdded.count, 1)
        XCTAssertEqual(jamfProInstance.packagesUpdated.count, 1)
    }

    func test_copyFiles_withSrcAndDstFilesWithSelectionForceWithJamfProInstance() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestSrcFiles(dp: srcDp)
        let selectedItems: [DpFile] = [ srcDp.dpFiles.files[0], srcDp.dpFiles.files[3], srcDp.dpFiles.files[6]]
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestDstFiles(dp: dstDp)
        let jamfProInstance = MockJamfProInstance()
        jamfProInstance.packages = packagesFromDpFiles(dpFiles: dstDp.dpFiles.files)
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: selectedItems, dstDp: dstDp, jamfProInstance: jamfProInstance, forceSync: true, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNotNil(findLogMessage(messageString: "Finished synchronizing from TestSrcDp (local) to TestDstDp (local)"))
        XCTAssertEqual(synchronizationProgress.totalSize, 512344)
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 333333)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 512344)
        XCTAssertEqual(jamfProInstance.filesAdded.count, 1)
        XCTAssertEqual(jamfProInstance.packagesUpdated.count, 2)
    }

    // MARK: - transferLocalFiles tests

    func test_sizeOfFile_withMockFileManager() throws {
        // Simple test to verify sizeOfFile works with mockFileManager
        let path = "/test/file.pkg"
        mockFileManager.fileAttributes = [path: [.size: Int64(999999)]]

        let testDp = DistributionPoint(name: "Test", fileManager: mockFileManager)
        let url = URL(fileURLWithPath: path)

        let size = testDp.sizeOfFile(fileUrl: url)
        XCTAssertEqual(size, 999999, "sizeOfFile should return the size from mockFileManager")
    }

    func test_convertFileUrlsToDpFiles_withMockFileManager() throws {
        // Test that convertFileUrlsToDpFiles correctly gets sizes from mockFileManager
        let path1 = "/source/directory/file1.pkg"
        let path2 = "/source/directory/file2.pkg"
        mockFileManager.fileAttributes = [path1: [.size: Int64(12345678)], path2: [.size: Int64(456)]]

        let testDp = MockDistributionPoint(name: "Test", fileManager: mockFileManager)
        let urls = [URL(fileURLWithPath: path1), URL(fileURLWithPath: path2)]

        let dpFiles = testDp.convertFileUrlsToDpFiles(fileUrls: urls)

        XCTAssertEqual(dpFiles.count, 2)
        XCTAssertEqual(dpFiles[0].name, "file1.pkg")
        XCTAssertEqual(dpFiles[0].size, 12345678, "First file should have correct size")
        XCTAssertEqual(dpFiles[1].name, "file2.pkg")
        XCTAssertEqual(dpFiles[1].size, 456, "Second file should have correct size")
    }

    func test_transferLocalFiles_withFiles() throws {
        // Given
        let path1 = "/source/directory/file1.pkg"
        let path2 = "/source/directory/file2.pkg"
        let path3 = "/source/directory/file3.pkg"
        let filesToTransfer = [ URL(fileURLWithPath: path1), URL(fileURLWithPath: path2), URL(fileURLWithPath: path3) ]
        mockFileManager.fileAttributes = [path1 : [.size : Int64(12345678)], path2 : [.size : Int64(456)], path3 : [.size : Int64(1111)]]

        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        let jamfProInstance = MockJamfProInstance()
        jamfProInstance.packages = packagesFromDpFiles(dpFiles: dstDp.dpFiles.files)
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await dstDp.transferLocalFiles(fileUrls: filesToTransfer, jamfProInstance: jamfProInstance, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        print("Test results:")
        print("  dstDp.transferItems.count: \(dstDp.transferItems.count)")
        for (i, item) in dstDp.transferItems.enumerated() {
            print("  Item \(i): \(item.srcFile.name), size=\(item.srcFile.size ?? -1)")
        }
        print("  totalSize: \(synchronizationProgress.totalSize)")
        print("  currentFileSizeTransferred: \(String(describing: synchronizationProgress.currentFileSizeTransferred))")
        print("  currentTotalSizeTransferred: \(synchronizationProgress.currentTotalSizeTransferred)")

        // XCTAssertNotNil(findLogMessage(messageString: "Finished synchronizing from Selected local files to TestDstDp (local)"))
        XCTAssertEqual(dstDp.transferItems.count, 3, "Should have transferred 3 files")
        XCTAssertEqual(synchronizationProgress.totalSize, 12347245)
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 1111)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 12347245)
    }

    func test_transferLocalFiles_noFiles() throws {
        // Given
        let filesToTransfer: [URL] = []

        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        let jamfProInstance = MockJamfProInstance()
        jamfProInstance.packages = packagesFromDpFiles(dpFiles: dstDp.dpFiles.files)
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await dstDp.transferLocalFiles(fileUrls: filesToTransfer, jamfProInstance: jamfProInstance, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNotNil(findLogMessage(messageString: "Finished synchronizing from Selected local files to TestDstDp (local)"))
        XCTAssertEqual(synchronizationProgress.totalSize, 0)
        XCTAssertNil(synchronizationProgress.currentFileSizeTransferred)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 0)
    }

    // MARK: - deleteFilesNotOnSource tests

    func test_deleteFilesNotOnSource_withFolderDpDestination() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestSrcFiles(dp: srcDp)
        let synchronizationProgress = SynchronizationProgress()
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestDstFiles(dp: dstDp)

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await dstDp.deleteFilesNotOnSource(srcDp: srcDp, progress: synchronizationProgress, dryRun: false)

            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertEqual(dstDp.filesDeleted.count, 1)
        if dstDp.filesDeleted.count > 0 {
            XCTAssertEqual(dstDp.filesDeleted[0].name, "MissingOnSrc.dmg")
        }
    }

    // MARK: - transferLocal tests

    func test_transferLocal_badFileUrl() throws {
        // Given
        let localPath = "/path"
        let fileName = "fileName.pkg"
        let srcFile = DpFile(name: fileName, size: 123456789)
        let synchronizationProgress = SynchronizationProgress()

        let expectationCompleted = XCTestExpectation()
        Task {
            do {
                // When
                try await dp.transferLocal(localPath: localPath, srcFile: srcFile, moveFrom: nil, progress: synchronizationProgress)

                // Then
                XCTFail("It should have failed with DistributionPointError.badFileUrl")
            } catch DistributionPointError.badFileUrl {
                // All good
            }

            // For this type of DP, nothing happens, but need to make sure it returns without error.
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)
    }

    func test_transferLocal_copy() throws {
        // Given
        let localPath = "/dst/path"
        let fileName = "fileName.pkg"
        let srcFile = DpFile(name: fileName, fileUrl: URL(fileURLWithPath: "/src/path/fileName.pkg"), size: 123456789)
        let synchronizationProgress = SynchronizationProgress()
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        synchronizationProgress.printToConsole = true // So it will update before the test is over
        synchronizationProgress.currentTotalSizeTransferred = 1234

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await dstDp.transferLocal(localPath: localPath, srcFile: srcFile, moveFrom: nil, progress: synchronizationProgress)

            // For this type of DP, nothing happens, but need to make sure it returns without error.
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertEqual(mockFileManager.itemRemoved, URL(fileURLWithPath: "/dst/path/fileName.pkg"))
        XCTAssertEqual(mockFileManager.srcItemCopied, URL(fileURLWithPath: "/src/path/fileName.pkg"))
        XCTAssertEqual(mockFileManager.dstItemCopied, URL(fileURLWithPath: "/dst/path/fileName.pkg"))
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 123456789)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 123458023)
    }

    func test_transferLocal_removeFailed() throws {
        // Given
        let localPath = "/dst/path"
        let fileName = "fileName.pkg"
        let srcFile = DpFile(name: fileName, fileUrl: URL(fileURLWithPath: "/src/path/fileName.pkg"), size: 123456789)
        let synchronizationProgress = SynchronizationProgress()
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        mockFileManager.removeItemError = TestErrors.SomethingWentHaywire
        synchronizationProgress.printToConsole = true // So it will update before the test is over
        synchronizationProgress.currentTotalSizeTransferred = 1234

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await dstDp.transferLocal(localPath: localPath, srcFile: srcFile, moveFrom: nil, progress: synchronizationProgress)

            // For this type of DP, nothing happens, but need to make sure it returns without error.
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertNil(mockFileManager.itemRemoved)
        XCTAssertEqual(mockFileManager.srcItemCopied, URL(fileURLWithPath: "/src/path/fileName.pkg"))
        XCTAssertEqual(mockFileManager.dstItemCopied, URL(fileURLWithPath: "/dst/path/fileName.pkg"))
        XCTAssertEqual(synchronizationProgress.currentFileSizeTransferred, 123456789)
        XCTAssertEqual(synchronizationProgress.currentTotalSizeTransferred, 123458023)
    }

    func test_transferLocal_copyFailed() throws {
        // Given
        let localPath = "/dst/path"
        let fileName = "fileName.pkg"
        let srcFile = DpFile(name: fileName, fileUrl: URL(fileURLWithPath: "/src/path/fileName.pkg"), size: 123456789)
        let synchronizationProgress = SynchronizationProgress()
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        mockFileManager.copyError = TestErrors.SomethingWentHaywire

        let expectationCompleted = XCTestExpectation()
        Task {
            do {
                // When
                try await dstDp.transferLocal(localPath: localPath, srcFile: srcFile, moveFrom: nil, progress: synchronizationProgress)

                // Then
                XCTFail("It should have thrown an exception")
            } catch TestErrors.SomethingWentHaywire {
                // All is well
            }

            // For this type of DP, nothing happens, but need to make sure it returns without error.
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertEqual(mockFileManager.itemRemoved, URL(fileURLWithPath: "/dst/path/fileName.pkg"))
        XCTAssertNil(mockFileManager.srcItemCopied)
        XCTAssertNil(mockFileManager.dstItemCopied)
    }

    // MARK: - In-house app and eBook file tests

    func test_isAppOrEbookFile_appAndEbookExtensions() throws {
        // Given
        let fileNames = ["App.ipa", "Book.epub", "Manual.pdf", "Story.ibooks", "UPPERCASE.IPA", "Mixed Case.EPub", "Name With Spaces+Plus.pdf"]

        // Then
        for fileName in fileNames {
            XCTAssertTrue(DistributionPoint.isAppOrEbookFile(name: fileName), fileName)
        }
    }

    func test_isAppOrEbookFile_otherExtensions() throws {
        // Given
        let fileNames = ["Package.pkg", "Package.mpkg", "Image.dmg", "Package.pkg.zip", "Archive.zip", "App.ipa.zip", "ipa", "NoExtension", "Notes.txt"]

        // Then
        for fileName in fileNames {
            XCTAssertFalse(DistributionPoint.isAppOrEbookFile(name: fileName), fileName)
        }
    }

    func test_supportsAppAndEbookFiles_byDistributionPointType() throws {
        // Then
        XCTAssertFalse(dp.supportsAppAndEbookFiles)
        XCTAssertTrue(Jcds2Dp().supportsAppAndEbookFiles)
        XCTAssertTrue(FolderDp(name: "TestFolderDp", filePath: "/Test/Path").supportsAppAndEbookFiles)
        XCTAssertFalse(GeneralCloudDp().supportsAppAndEbookFiles)
        XCTAssertFalse(FileShareDp(jamfProId: 1, name: "TestFileShareDp", address: "fileshare.example.com", isMaster: false, connectionType: .smb, shareName: "CasperShare", workgroupOrDomain: "", sharePort: 445, readOnlyUsername: nil, readOnlyPassword: nil, readWriteUsername: nil, readWritePassword: nil).supportsAppAndEbookFiles)
    }

    func test_includeAppAndEbookFiles_offByDefault() throws {
        // Then
        XCTAssertFalse(dp.includeAppAndEbookFiles)
        XCTAssertFalse(Jcds2Dp().includeAppAndEbookFiles)
        XCTAssertFalse(FolderDp(name: "TestFolderDp", filePath: "/Test/Path").includeAppAndEbookFiles)
    }

    func test_isAcceptableForDp_appAndEbookFiles_excludedByDefault() throws {
        // Given
        let folderDp = FolderDp(name: "TestFolderDp", filePath: "/Test/Path", fileManager: mockFileManager)

        // Then
        for fileName in ["App.ipa", "Book.epub", "Manual.pdf", "Story.ibooks"] {
            XCTAssertFalse(folderDp.isAcceptableForDp(url: URL(fileURLWithPath: "/Test/Path/" + fileName)), fileName)
        }
    }

    func test_isAcceptableForDp_appAndEbookFiles_excludedWhenDpCannotHostThem() throws {
        // Given
        dp.includeAppAndEbookFiles = true

        // Then
        for fileName in ["App.ipa", "Book.epub", "Manual.pdf", "Story.ibooks"] {
            XCTAssertFalse(dp.isAcceptableForDp(url: URL(fileURLWithPath: "/Test/Path/" + fileName)), fileName)
        }
    }

    func test_isAcceptableForDp_appAndEbookFiles_includedWhenEnabledAndSupported() throws {
        // Given
        let folderDp = FolderDp(name: "TestFolderDp", filePath: "/Test/Path", fileManager: mockFileManager)
        folderDp.includeAppAndEbookFiles = true

        // Then
        for fileName in ["App.ipa", "Book.epub", "Manual.pdf", "Story.ibooks", "UPPERCASE.IPA"] {
            XCTAssertTrue(folderDp.isAcceptableForDp(url: URL(fileURLWithPath: "/Test/Path/" + fileName)), fileName)
        }
    }

    func test_isAcceptableForDp_packagesUnchangedWhenAppAndEbookFilesIncluded() throws {
        // Given
        let folderDp = FolderDp(name: "TestFolderDp", filePath: "/Test/Path", fileManager: mockFileManager)
        folderDp.includeAppAndEbookFiles = true

        // Then
        for fileName in ["Package.pkg", "Package.mpkg", "Image.dmg", "Package.pkg.zip", "Package.mpkg.zip"] {
            XCTAssertTrue(folderDp.isAcceptableForDp(url: URL(fileURLWithPath: "/Test/Path/" + fileName)), fileName)
        }
        for fileName in ["Archive.zip", "Notes.txt"] {
            XCTAssertFalse(folderDp.isAcceptableForDp(url: URL(fileURLWithPath: "/Test/Path/" + fileName)), fileName)
        }
    }

    func test_isAcceptableForDp_appOrEbookDirectoryExcluded() throws {
        // Given
        let folderDp = FolderDp(name: "TestFolderDp", filePath: "/Test/Path", fileManager: mockFileManager)
        folderDp.includeAppAndEbookFiles = true
        mockFileManager.fileExistsResponseProvider = { _, isDirectory in
            isDirectory?.pointee = true
            return true
        }

        // Then
        XCTAssertFalse(folderDp.isAcceptableForDp(url: URL(fileURLWithPath: "/Test/Path/Folder.ipa")))
    }

    func test_copyFiles_appAndEbookFiles_noPackageRecords() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestAppAndEbookFiles(dp: srcDp)
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        dstDp.supportsAppAndEbookFiles = true
        dstDp.includeAppAndEbookFiles = true
        let jamfProInstance = MockJamfProInstance()
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true // Not as testable otherwise since it does it in the main thread, which may not happen until after the test is completed

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: [], dstDp: dstDp, jamfProInstance: jamfProInstance, forceSync: false, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertEqual(dstDp.transferItems.map { $0.srcFile.name }, ["Package.pkg", "App.ipa", "Book.epub"])
        XCTAssertEqual(jamfProInstance.filesAdded.map { $0.name }, ["Package.pkg"])
        XCTAssertEqual(jamfProInstance.packagesUpdated.count, 0)
    }

    func test_copyFiles_appAndEbookFiles_existingPackageWithSameNameNotUpdated() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        srcDp.dpFiles.files = [DpFile(name: "App.ipa", size: 200)]
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        dstDp.supportsAppAndEbookFiles = true
        dstDp.includeAppAndEbookFiles = true
        let jamfProInstance = MockJamfProInstance()
        jamfProInstance.packages = packagesFromDpFiles(dpFiles: srcDp.dpFiles.files)
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: [], dstDp: dstDp, jamfProInstance: jamfProInstance, forceSync: false, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertEqual(dstDp.transferItems.count, 1)
        XCTAssertEqual(jamfProInstance.filesAdded.count, 0)
        XCTAssertEqual(jamfProInstance.packagesUpdated.count, 0)
    }

    func test_copyFiles_appAndEbookFiles_skippedWhenDstCannotHostThem() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestAppAndEbookFiles(dp: srcDp)
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: [], dstDp: dstDp, jamfProInstance: nil, forceSync: false, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertEqual(dstDp.transferItems.map { $0.srcFile.name }, ["Package.pkg"])
    }

    func test_copyFiles_selectedAppAndEbookFiles_skippedWhenDstCannotHostThem() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        addTestAppAndEbookFiles(dp: srcDp)
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        dstDp.includeAppAndEbookFiles = true // Enabled, but this kind of distribution point can't host them
        let synchronizationProgress = SynchronizationProgress()
        synchronizationProgress.printToConsole = true

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await srcDp.copyFiles(selectedItems: srcDp.dpFiles.files, dstDp: dstDp, jamfProInstance: nil, forceSync: true, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertEqual(dstDp.transferItems.map { $0.srcFile.name }, ["Package.pkg"])
    }

    func test_filesToRemove_excludesAppAndEbookFiles() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestAppAndEbookFiles(dp: dstDp)
        dstDp.dpFiles.files.append(DpFile(name: "Manual.PDF", size: 400))

        // When
        let filesToRemove = dstDp.filesToRemove(srcDp: srcDp)

        // Then
        XCTAssertEqual(filesToRemove.map { $0.name }, ["Package.pkg"])
    }

    func test_deleteFilesNotOnSource_appAndEbookFilesNotDeleted() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        dstDp.supportsAppAndEbookFiles = true
        dstDp.includeAppAndEbookFiles = true
        addTestAppAndEbookFiles(dp: dstDp)
        let synchronizationProgress = SynchronizationProgress()

        let expectationCompleted = XCTestExpectation()
        Task {
            // When
            try await dstDp.deleteFilesNotOnSource(srcDp: srcDp, progress: synchronizationProgress, dryRun: false)
            expectationCompleted.fulfill()
        }
        wait(for: [expectationCompleted], timeout: 5)

        // Then
        XCTAssertEqual(dstDp.filesDeleted.map { $0.name }, ["Package.pkg"])
    }

    // MARK: - removesAllDeletableFiles tests

    func test_removesAllDeletableFiles_allPackagesRemovedWithAppAndEbookFilesRemaining() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestAppAndEbookFiles(dp: dstDp)
        let filesToRemove = dstDp.filesToRemove(srcDp: srcDp)

        // When
        let result = dstDp.removesAllDeletableFiles(filesToRemove)

        // Then
        XCTAssertTrue(result)
    }

    func test_removesAllDeletableFiles_somePackagesRemain() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        srcDp.dpFiles.files.append(DpFile(name: "Package.pkg", size: 100))
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestAppAndEbookFiles(dp: dstDp)
        dstDp.dpFiles.files.append(DpFile(name: "Other.pkg", size: 500))
        let filesToRemove = dstDp.filesToRemove(srcDp: srcDp)

        // When
        let result = dstDp.removesAllDeletableFiles(filesToRemove)

        // Then
        XCTAssertEqual(filesToRemove.map { $0.name }, ["Other.pkg"])
        XCTAssertFalse(result)
    }

    func test_removesAllDeletableFiles_onlyAppAndEbookFilesOnDestinationMatchesEmptyDestination() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        addTestAppAndEbookFiles(dp: dstDp)
        dstDp.dpFiles.files.removeAll { $0.name == "Package.pkg" }
        let filesToRemove = dstDp.filesToRemove(srcDp: srcDp)

        // When
        let result = dstDp.removesAllDeletableFiles(filesToRemove)

        // Then it is treated the same as an empty destination, since app and eBook files are never deleted
        XCTAssertTrue(filesToRemove.isEmpty)
        XCTAssertTrue(result)
    }

    func test_removesAllDeletableFiles_emptyDestinationKeepsExistingBehavior() throws {
        // Given
        let srcDp = MockDistributionPoint(name: "TestSrcDp", fileManager: mockFileManager)
        let dstDp = MockDistributionPoint(name: "TestDstDp", fileManager: mockFileManager)
        let filesToRemove = dstDp.filesToRemove(srcDp: srcDp)

        // When
        let result = dstDp.removesAllDeletableFiles(filesToRemove)

        // Then the result matches the original check, which compared against every file on the destination
        XCTAssertEqual(result, filesToRemove.count == dstDp.dpFiles.files.count)
        XCTAssertTrue(result)
    }

    // MARK: - Private helpers

    private func addTestAppAndEbookFiles(dp: DistributionPoint) {
        dp.dpFiles.files.append(DpFile(name: "Package.pkg", size: 100))
        dp.dpFiles.files.append(DpFile(name: "App.ipa", size: 200))
        dp.dpFiles.files.append(DpFile(name: "Book.epub", size: 300))
    }

    private func findLogMessage(messageString: String) -> LogMessage? {
        return logMessages.first { $0.message == messageString }
    }

    private func addTestSrcFiles(dp: DistributionPoint) {
        let checksums1 = Checksums()
        checksums1.updateChecksum(Checksum(type: .SHA_512, value: "abcdef123456"))
        dp.dpFiles.files.append(DpFile(name: "MatchingSha512.pkg", size: 123456, checksums: checksums1))

        let checksums2 = Checksums()
        checksums2.updateChecksum(Checksum(type: .SHA_512, value: "a1b2c3d4e5"))
        dp.dpFiles.files.append(DpFile(name: "MismatchedSha512.dmg", size: 890, checksums: checksums2))

        let checksums3 = Checksums()
        checksums3.updateChecksum(Checksum(type: .MD5, value: "a1b2c3"))
        dp.dpFiles.files.append(DpFile(name: "MatchingMd5.pkg", size: 12345678, checksums: checksums3))

        let checksums4 = Checksums()
        checksums4.updateChecksum(Checksum(type: .MD5, value: "bad123"))
        dp.dpFiles.files.append(DpFile(name: "MismatchedMd5.pkg", size: 55555, checksums: checksums4))

        dp.dpFiles.files.append(DpFile(name: "SizeMatched.pkg", size: 11111111))

        dp.dpFiles.files.append(DpFile(name: "SizeMismatch.pkg", size: 2222))

        dp.dpFiles.files.append(DpFile(name: "MissingOnDst.dmg", size: 333333))
    }

    private func addTestDstFiles(dp: DistributionPoint) {
        let checksums1 = Checksums()
        checksums1.updateChecksum(Checksum(type: .SHA_512, value: "abcdef123456"))
        dp.dpFiles.files.append(DpFile(name: "MatchingSha512.pkg", size: 123456, checksums: checksums1))

        let checksums2 = Checksums()
        checksums2.updateChecksum(Checksum(type: .SHA_512, value: "a1b2c3d4e5f6"))
        dp.dpFiles.files.append(DpFile(name: "MismatchedSha512.dmg", size: 890, checksums: checksums2))

        let checksums3 = Checksums()
        checksums3.updateChecksum(Checksum(type: .MD5, value: "a1b2c3"))
        dp.dpFiles.files.append(DpFile(name: "MatchingMd5.pkg", size: 12345678, checksums: checksums3))

        let checksums4 = Checksums()
        checksums4.updateChecksum(Checksum(type: .MD5, value: "bad12345"))
        dp.dpFiles.files.append(DpFile(name: "MismatchedMd5.pkg", size: 55555, checksums: checksums4))

        dp.dpFiles.files.append(DpFile(name: "SizeMatched.pkg", size: 11111111))

        dp.dpFiles.files.append(DpFile(name: "SizeMismatch.pkg", size: 22222))

        dp.dpFiles.files.append(DpFile(name: "MissingOnSrc.dmg", size: 456789))
    }

    private func packagesFromDpFiles(dpFiles: [DpFile]) -> [Package] {
        var packages: [Package] = []
        for dpFile in dpFiles {
            packages.append(packagesFromDpFile(dpFile: dpFile))
        }
        return packages
    }

    private func packagesFromDpFile(dpFile: DpFile) -> Package {
        return Package(jamfProId: 0, displayName: dpFile.name, fileName: dpFile.name, category: "", size: dpFile.size, checksums: dpFile.checksums)
    }
}
