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

			// Add file size to total size
			totalFileSize += fileSizeMB;

			// Check for PDF file type
			if (currentFile.type !== "application/pdf") {
				Helper.showMessage('Error', 'Only PDF files are allowed.', null, Ext.MessageBox.ERROR);
				return;
			}

			// Add valid PDF file to the object
			filesObj.push({
				fileName: currentFile.name,
				file: currentFile
			});
		}

		// Check if the total size of all files exceeds 500 MB
		if (totalFileSize > 500) {
			Helper.showMessage('Error', 'The total size of all selected files exceeds the 500 MB limit.', null, Ext.MessageBox.ERROR);
			filefield.setRawValue(""); // Clear the input field
			filefield.fileInputEl.dom.value = ''; // Manually reset the file input to trigger the change event again
			return;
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
		var fileNames = [];
		if(fileList.length == 0){
			Helper.showMessage('Warning', 'Please select files before upload', null, Ext.MessageBox.WARNING);
			return;
		}
		//Sorting the files based on the file size
		var sortedFiles = fileList.sort(function(a, b) {
			return b.data.file.size - a.data.file.size;
		});
		var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
		var timecardListStore = timecardView.viewModel.data.timecardList.data.items;
		for(var i=0; i<timecardListStore.length; i++){
			if(timecardListStore[i].data.totalGross == 0){
				Helper.showMessage('Info', 'There are timecards with zero gross, please compute and try to upload again.', Ext.MessageBox.OK, Ext.MessageBox.INFO);
				me.onCancelClicked();
				return;
			}
		}				
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var regex = /[^a-zA-Z0-9_\- .]/; // Regex to check for special characters
		var invalidFiles = [];
		// Loop through each file and check for special characters
		for (var i = 0; i < sortedFiles.length; i++) {
			if (regex.test(sortedFiles[i].data.fileName)) {
				invalidFiles.push(sortedFiles[i].data.fileName);
			}
		}

		if (invalidFiles.length > 0) {
			// Show validation message if any files have special characters
			Helper.showMessage('Error', 'The following files have special characters. Only A-Z, a-z, 0-9, "_", "-", and "." are allowed. Please remove them and upload the files again:<br><ul>' + invalidFiles.map(function(file) {return '<li>' + file + '</li>'}).join('')+'</ul>',Ext.MessageBox.OK,null, Ext.MessageBox.WARNING);
			me.onCancelClicked();
			return;
		}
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
	}
});