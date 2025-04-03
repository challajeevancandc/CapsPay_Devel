/**
 * Upload Search view controller
 * 
 * @author shaun
 */

Ext.define('CapsPay.view.common.uploadsearch.UploadSearchController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.uploadsearch-viewctrl',

	onFileChange : function(filefield, file, value, e) {
		var me = this;
		var files = filefield.fileInputEl.dom.files;

		// Clean up the file path for display
		var cleanedFileName = file.replace(/^c:\\fakepath\\/i, '');
		filefield.setRawValue(cleanedFileName);

		if (!files) {
			return;
		}

		// Validate number of files
		if (files.length >= 301) {
			Helper.showMessage('Warning', 'Please select only 300 files.', null, Ext.MessageBox.WARNING);
			filefield.setRawValue(""); // Clear the input field
			filefield.fileInputEl.dom.value = '';// Manually reset the file input to trigger the change event again
			return;
		}

		var filesObj = [];
		var totalFileSize = 0;

		// Loop through each file for validation
		for (var i = 0; i < files.length; i++) {
			var currentFile = files[i];
			var fileSizeMB = currentFile.size / (1024 * 1024); // Convert size to MB
			// Check for PDF file type
			if (currentFile.type !== "application/pdf") {
				Helper.showMessage('Error', 'Only PDF files are allowed.', null, Ext.MessageBox.ERROR);
				return;
			} else if (fileSizeMB > 500) { // Check for file size limit
				if (Helper.isClientUser()) {
					Helper.showMessage(
						'Error',
						'The selected file <b>' + currentFile.name + '</b> exceeds the maximum allowed size of 500 MB. Please choose a smaller file or contact your CAPS coordinator for assistance.',
						null,
						Ext.MessageBox.ERROR
					);
				} else {
					Helper.showMessage(
						'Error',
						'The selected file <b>' + currentFile.name + '</b> exceeds the maximum allowed size of 500 MB. Please choose a smaller file.',
						null,
						Ext.MessageBox.ERROR
					);
				}
				filefield.setRawValue(""); // Clear the input field
				filefield.fileInputEl.dom.value = ''; // Manually reset the file input to trigger the change event again
				return;
			}
			// Add valid PDF file to the object
			filesObj.push({
				fileName: currentFile.name,
				file: currentFile
			});
		}
        var importGrid = me.lookupReference('uploadSearchGrid');
		var impStore = importGrid.getStore();
		impStore.files=files;
		impStore.loadData(filesObj);
		importGrid.getSelectionModel().selectAll();
	},
	
	onUploadClicked : function(filefield, e){
		var me = this, fileList = [];
		var fileList = me.lookupReference('uploadSearchGrid').getSelectionModel().getSelection();
		var uploadTimecardBtn = Ext.ComponentQuery.query('#isUploadTimecardBtn')[0];
	    // Check if any files are selected
		if(fileList.length == 0){
			Helper.showMessage('Warning', 'Please select files before upload', null, Ext.MessageBox.WARNING);
			return;
		}
		var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
		var timecardListStore = timecardView.viewModel.data.timecardList.data.items;
		for(var i=0; i<timecardListStore.length; i++){
			if(timecardListStore[i].data.totalGross == 0){
				Helper.showMessage('Info', 'There are timecards with zero gross, please compute and try to upload again.', Ext.MessageBox.OK, Ext.MessageBox.INFO);
				me.onCancelClicked();
				return;
			}
		}
		//Sorting the files based on the file size
		var sortedFiles = fileList.sort(function(a, b) {
			return b.data.file.size - a.data.file.size;
		});
		var invalidFileList = [];
		var modifiedFileList = [];
		var errorShown = false;  // Flag to track if the error popup has been shown
		// Loop through each file and check for special characters
		sortedFiles.forEach(function(file) {
			var regex = /[^a-zA-Z0-9_\- .]/g; // Add the 'g' flag to make the regex global
			var fileNameWithoutExtension = file.data.fileName.replace(/\.[^/.]+$/, ''); // Remove the file extension

			// Check if the base file name has all characters matching the regex pattern
			if (/^[^a-zA-Z0-9_\- .]*$/.test(fileNameWithoutExtension)) {
				errorShown = true;  // Set the flag when the error popup is shown
				Helper.showMessage('Error', 'All characters of one or more filenames are invalid, please rename these files and try again.', Ext.MessageBox.OK, Ext.MessageBox.ERROR);
				return;
			}

			// Check if the fileName contains only characters matching the regex pattern
			if (regex.test(file.data.fileName)) {
				invalidFileList.push(file.data.fileName);
				var modifiedValue = file.data.fileName.replace(regex, ''); // Using replace instead of replaceAll
				modifiedFileList.push(modifiedValue);
			}
		});
		if (!errorShown && invalidFileList.length > 0) {
			// Show validation message if any files have special characters
			var errorMsg = '<div style="max-height: 300px; overflow-y: auto; font-family: Arial, sans-serif; padding: 10px;">' +
				'<p><strong>The following files are renamed to remove special characters, please review and click OK to proceed. Note that only A-Z, a-z, 0-9, "_", "-", and "." are allowed in a filename.</strong></p>' +
				'<ul style="padding-left: 20px; list-style-type: disc;">';

			invalidFileList.forEach(function(file, index) {
				errorMsg += '<li style="margin-bottom: 5px;">' +
					'<span style="color: red; font-weight: bold;">' + file + '</span>' +
					'<br>&#10145; <span style="font-weight: bold;">The modified file name is:</span>' +
					'<span style="color: green; font-weight: bold;">' + modifiedFileList[index] + '</span>' +
					'</li>';
			});
			errorMsg += '</ul></div>';

			Ext.Msg.show({
				title : 'Info',
				msg: errorMsg,
				buttons : Ext.Msg.OKCANCEL,
				icon : Ext.MessageBox.INFO,
				closable : false,
				fn : function(btn) {
					if (btn == 'ok') {
						me.uploadFiles(sortedFiles);
					} else {
						me.onCancelClicked();
						return;
					}
				}
			});
		} else if (!errorShown) {
			me.uploadFiles(sortedFiles);
		}
	},
	uploadFiles : function (sortedFiles) {
		var me = this;
		var fileNames = [];
		var uploadTimecardBtn = Ext.ComponentQuery.query('#isUploadTimecardBtn')[0];
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		for (var i = 0; i < sortedFiles.length; i++) {
			fileNames.push(sortedFiles[i].data.fileName);
		}
		uploadTimecardBtn.disable();
		var fileUploadCount = 0; // Count number of uploads initiated
		var totalFiles = sortedFiles.length;
		Ext.Ajax.request({
			url: 'timecardController/saveUploadFileDetails',
			method: 'POST',
			timeout : 180000,
			jsonData: { // Use jsonData to send the data as JSON
				fileNames: fileNames,
				batchId: batchId,
				userId: Helper.getLoginUserId()
			},
			headers: {
				'Content-Type': 'application/json'
			},
			success: function(response) {
				// Parse the JSON response
				var fileInputIds = Ext.decode(response.responseText);
				if (fileInputIds != null && fileInputIds.length > 0 && fileInputIds.length == totalFiles) {
					// Iterate over each file and upload asynchronously
					if(!Helper.isClientUser()){
						Ext.Msg.alert('Info', 'File upload to Studio+ initiated and scheduled to upload in sometime');
					}
					sortedFiles.forEach(function(fileItem, index) {
						var xhr = new XMLHttpRequest();
						var fd = new FormData();
						xhr.open('POST', 'timecardController/uploadReviewTimecardFile', true);
						fd.append('fileList', fileItem.data.file);
						fd.append('batchId', batchId);
						fd.append('createdBy', Helper.getLoginUserId());
						fd.append('iteration', index);
						fd.append('fileInputId', fileInputIds[index]);
						xhr.onreadystatechange = function () {
							try {
								if (xhr.readyState === 4) { // Once request is complete (readyState 4)
									if (xhr.status === 200) { // If status is 200 (OK), handle the response
										var response = Ext.decode(xhr.responseText);
										var tcReviewLogBtn = Ext.ComponentQuery.query('#tcReviewLogBtn')[0];
										if (response && response.status == "Success") {
											if(!Helper.isClientUser())tcReviewLogBtn.show();
											// Ext.MessageBox.hide();
											fileUploadCount++; // Increment after successful upload
										} else {
											tcReviewLogBtn.show();
											// Ext.MessageBox.hide();
											Ext.Msg.alert('Info', response.msg);
										}
									} else {
										// If the status is not 200 (i.e., an error occurred)
										Ext.Msg.alert('Error', 'Upload failed with status ' + xhr.status + ' for this file - ' + fileItem.data.fileName);
									}
									// Check if all files are processed
									if (fileUploadCount === totalFiles) {
										// Disable the button only after all files are uploaded
										if(me.uploadTimecardBtn)me.uploadTimecardBtn.disable();
										Ext.MessageBox.hide();
									}
								}
							} catch (e) {
								Ext.MessageBox.hide();
								Ext.Msg.alert('Status', 'Exception: ' + e.message);
							}
						};
						// Send the file data
						xhr.send(fd);
					});
					me.onCancelClicked();
				} else {
					// Show error message if the response is empty
					Ext.Msg.alert('Error', 'An error occurred while uploading the files. Please try again.');
				}
			},
			failure: function(response) {
				// Handle failure
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},

	onDecline : function(grid, rowIndex, colIndex){
		var me = this;
		var importFile = me.lookupReference('importFileRef');
		var rec = grid.getStore().getAt(rowIndex);
		if(importFile != null && importFile.value == rec.data.fileName){
			importFile.fileInputEl.dom.value = "";
			importFile.setRawValue('');
		}
		var store = grid.getStore();
		store.remove(rec);
	},
	
	onCancelClicked : function() {
		var me = this, view = me.getView();
		var importGrid = me.lookupReference('uploadSearchGrid');
		var impStore = importGrid.getStore();
		impStore.removeAll();
		var filesUploadedToFMSGrid = me.lookupReference('filesUploadedToFMSGrid');
		if (filesUploadedToFMSGrid != null) {
			var filesUploadedToFMSStore = filesUploadedToFMSGrid.getStore();
			filesUploadedToFMSStore.removeAll();
		}
		view.destroy();
	},
	
	onFileChanges : function(filefield, file, value, e) {
		var me = this, filesObj = [];
		var extension , fileFormats;
		var files = filefield.fileInputEl.dom.files;
		var newValue = file.replace(/^c:\\fakepath\\/i, '');
		filefield.setRawValue(newValue);
        if (files) {
			if(files.length >= 101){
				Helper.showMessage('Warning', 'Please select only 100 files', null, Ext.MessageBox.WARNING);
				filefield.setRawValue("");
				return;
			}
			fileFormats = Helper.getFileFormatsByCategory('Batch');
            for (var i = 0; i < files.length; i++){
				var matchFound = false;				 
				extension =files[i].type;
				if(extension == ""){
					extension = files[i].name.substr(files[i].name.length-3,3);
				}
				for(var j=0;j<fileFormats.length;j++){
					if(extension == fileFormats[j]){
						matchFound = true;
						break;
					}			
				}
				if(matchFound){
						filesObj.push({fileName : files[i].name, file: files[i]});
				}else{
					Helper.showMessage('Error', 'File Format "'+ extension+'" Not Allowed, Please Retry With The Relevant File Formats', null, Ext.MessageBox.ERROR);
					return;
			}				
		} 
	}
        
        var importGrid = me.lookupReference('uploadSearchGrid');
		var impStore = importGrid.getStore();
		impStore.files=files;
		impStore.loadData(filesObj);
		importGrid.getSelectionModel().selectAll();
	},
	
	onUploadToFMSClicked : function(filefield, e){
	    var me = this, fileList = [];
		var fileList = me.lookupReference('uploadSearchGrid').getSelectionModel().getSelection();
		var tbUploadToFMSBtn= Ext.ComponentQuery.query('#isUploadToFMSBtn')[0];
		if(fileList.length == 0){
			Helper.showMessage('Warning', 'Please select files before upload', null, Ext.MessageBox.WARNING);
			return;
		}	
		var batchId = Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0].data.batchId;
		var paramsObject = {
			batchId: batchId

		};
		var me = this;
			Ext.Ajax.setTimeout(600000);
			Ext.Ajax.request({
				url: 'batchController/getOrganizationDetailsByBatchId',
				timeout: 600000,
				method: 'POST',
				params: paramsObject,
				headers: {
					"Accept": "application/json"
				},
				success: function (response) {
					try {
						response = Ext.decode(response.responseText);
							for (var i = 0; i < fileList.length; i++) {
								var xhr = new XMLHttpRequest();
								var fd = new FormData();
								var batchId = Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0].data.batchId;
								var projectId=Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0].data.projectId;
								xhr.open("POST", 'batchController/uploadBatchFileToFMS', true);
								//xhr.setRequestHeader('Content-Type', 'multipart/form-data');
								//xhr.setRequestHeader('Accept', 'application/json');
								fd.append('fileList', fileList[i].data.file);
								fd.append('batchId', batchId);
								fd.append('createdBy', Helper.getLoginUserId());
								fd.append('projectId', projectId);
								xhr.onreadystatechange = function () {
									try {
										if ((xhr.readyState === 4 || xhr.readyState === 2) && xhr.status === 200) {
											//handle the answer, in order to detect any server side error
											if (xhr.responseText) {
												var response = Ext.decode(xhr.responseText);
												if (response && response.status == "Success") {
													if (me.tbUploadToFMSBtn) me.tbUploadToFMSBtn.disable();
													//Ext.Msg.alert('Info', response.msg);
												} else if (response && response.status == "Error") {
													Ext.MessageBox.hide();
													//Ext.Msg.alert('Info', response.msg);
												}
											}
										}
									} catch (e) {
										Ext.MessageBox.hide();
										Ext.Msg.alert('Status', 'Exception: ' + e.Message);
									}
								};
								// Initiate a multipart/form-data upload
								xhr.send(fd);
							}
					} catch (ex) {
						Ext.MessageBox.hide();
						if (ex.Message) {
							Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
						}
					}
				},
				failure: function (response) {
					/*if (response.responseText) {
						Ext.Msg.alert('Error', response.responseText);
					}*/
				}
			});
		me.onCancelClicked();
		Ext.Msg.alert('Info', 'File upload to FMS initiated. Files will be uploaded in some time.  </br>  Please do not refresh or close your browser in the next 15-20 mins </br> to ensure files are uploaded successfully.');
		tbUploadToFMSBtn.disable();
	},

	getFilesUploadedToFMS: function (batchId) {
	    var me = this;
	    var filesUploadedToFMSStore = me.lookupReference('filesUploadedToFMSGrid').getStore();
	    var paramsObject = {
	        batchId: batchId
	    };
	    Ext.Ajax.request({
	        url: 'batchController/getFilesUploadedToFMS',
	        timeout : 6000000, // 120 seconds
	        method : 'GET',
	        params : paramsObject,
	        success : function(response) {
	            try {
	                var record = Ext.decode(response.responseText);
	                if (record!= null && record != '') {
	                    filesUploadedToFMSStore.loadData(record);
	                }
	            } catch(ex) {
	                // Hide the progress bar upon success of operation
	                Ext.MessageBox.hide();
	                if (ex.Message) {
	                    Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
	                }
	            }
	        },
	        failure : function(response) {
	            if (response.responseText) {
	                Ext.Msg.alert('Error', response.responseText);
	            }
	        }
	    });
	}
});