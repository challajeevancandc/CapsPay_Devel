/**
 * Upload Search view controller
 * 
 * @author shaun
 */

Ext.define('CapsPay.view.common.uploadsearch.UploadSearchController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.uploadsearch-viewctrl',

	onFileChange : function(filefield, e) {
		debugger;
		var me = this, filesObj = [];
		var files = filefield.fileInputEl.dom.files;     
		//var newValue = files.value.replace(/^c:\\fakepath\\/i, '');
		//files.setRawValue(newValue);
        if (files) {
            for (var i = 0; i < files.length; i++)
            filesObj.push({fileName : files[i].name, file: files[i]});
        }
        var importGrid = me.lookupReference('uploadSearchGrid');
		var impStore = importGrid.getStore();
		impStore.files=files;
		impStore.loadData(filesObj);
	},
	
	onUploadClicked : function(filefield, e){
		var me = this, fileList = [];
		//var selectedRecord = me.lookupReference('uploadSearchGrid').getSelectionModel().getSelection();
		var fileList = me.lookupReference('uploadSearchGrid').getSelectionModel().getSelection();
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var projectId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
		var clientId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
		Ext.Msg.alert('Info', 'File upload to Studio+ initiated and scheduled to upload in sometime');
		
		for(var i=0; i<fileList.length; i++){
			var xhr = new XMLHttpRequest();
	        var fd = new FormData();
	        xhr.open("POST", 'timecardController/uploadReviewTimecardFile', true);
	      //  xhr.setRequestHeader('Content-Type', 'multipart/form-data');
	        fd.append('fileList', fileList[i].data.file);
	        fd.append('batchId', batchId);
	        fd.append('createdBy', Helper.getLoginUserId());
	        xhr.onreadystatechange = function () {
	            try {
	                if ((xhr.readyState === 4 || xhr.readyState === 2) && xhr.status === 200) {
						me.onCancelClicked();
	                    //handle the answer, in order to detect any server side error
	                    if (xhr.responseText) {
	                        var response = Ext.decode(xhr.responseText);
	                        if (response && response.success) {
								Ext.MessageBox.hide();
								Ext.Msg.alert('Info', 'File uploaded successfully and scanning is in progress.');
	                        }
	                        else if (response && response.error) {
								Ext.MessageBox.hide();
   								Ext.Msg.alert('', action.response.responseText);
	                        }	
	                    }
	                } else if (xhr.readyState === 4 && xhr.status === 404) {
	
	                } else if (xhr.readyState === 2 && xhr.status === 500) {
	
	                } else if (xhr.status === 500) {
	
	                }
	            } catch (e) {
				debugger;
				me.onCancelClicked();
				Ext.MessageBox.hide();
				if (e.Message) {
					Ext.Msg.alert('Status', 'Exception: ' + e.Message);
				}
	          }
	        };
	        // Initiate a multipart/form-data upload
	        xhr.send(fd);	
		}
	},
	
	
	onDecline : function(grid, rowIndex, colIndex){
		var me = this;
		var rec = grid.getStore().getAt(rowIndex);
		var store = grid.getStore();
		store.remove(rec);
	},
	
	onCancelClicked : function() {
		var me = this, view = me.getView();
		var importGrid = me.lookupReference('uploadSearchGrid');
		var impStore = importGrid.getStore();
		impStore.removeAll();
		view.destroy();
	}
});