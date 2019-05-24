Ext.define('CapsPay.view.adminview.setup.costgroupdetails.OverHeadTypeImportWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-costgroupdetails-overheadtypeimportwindowcontroller-viewctrl',
	parentViewController : null,

	onFileChange : function(file, e) {
		var me = this;
		if (file.value === "") {
			return;
		}
		var newValue = file.value.replace(/^c:\\fakepath\\/i, '');
		file.setRawValue(newValue);
		var regExpress = new RegExp('(\.\)+(.xls|.xlsx)$');
		regExpress.test(file.value);
		if (file.value && !(regExpress.test(file.value))) {
			Helper.showMessage('Error', 'You must select Valid File', null, Ext.MessageBox.ERROR);
			return;
		} else {
			me.lookupReference('uploadBtn').enable();
			var importGrid = me.lookupReference('overHeadTypeImportGrid');
			var impStore = importGrid.getStore();
			impStore.getProxy().setReader('file.xls');
			var trackingKeyRecord = Helper.getCurrentTrackingKeyData();
			if (trackingKeyRecord != undefined && !Ext.isEmpty(trackingKeyRecord.tk1Name)) {
				impStore.getProxy().getMapping().tk1Value.source = trackingKeyRecord.tk1Name;
			} 
			impStore.loadFile(file.getEl().down('input[type=file]').dom.files[0]);
		}
	},

	uploadTemplateFile : function() {
		var me = this, view = me.getView();
		var importGrid = me.lookupReference('overHeadTypeImportGrid');
		var impStore = importGrid.getStore();
		var overheadDetailsList = [];
		var costGroupName = me.lookupReference('costCodeDetailRawValueRef').getValue();
		var costGroupCategoryName = me.lookupReference('overheadCategoryTypeNameCmb').getValue();
		costGroupCategoryName = costGroupCategoryName.replace(/ +/g, "");
		for (var i = 0; i < impStore.getCount(); i++ ) {
			var record = impStore.getAt(i).getData();
			
			if(costGroupName != record.costGroup){
				Helper.showMessage('Error', 'Invalid Cost Group ', null, Ext.MessageBox.ERROR);
				return;
			}
			var categorType = costGroupCategoryName.replace(/ +/g, "");
			var catTypeKey = categorType.split("-")[0];
			if(catTypeKey != record.categoryType.replace(/ +/g, "")){
				Helper.showMessage('Error', 'Invalid Category ', null, Ext.MessageBox.ERROR);
				return;
			}
			
			record.updateCount = 0;
			record.updateUser = Helper.getLoginData().securityUserId;
			record.costGroupId = me.lookupReference('costCodeDetailRef').getValue();
			record.categoryTypeId =  me.lookupReference('overheadCategoryTypeCmb').getValue();
			record.eorId = me.lookupReference('eorCmbRef').getValue();
			if (record.tk1Value != null && record.tk1Value.length > 0 
					&& record.tk1Value.length <= 20) {
				overheadDetailsList.push(record);
			} else {
				Helper.showMessage('Error', 'Invalid Overhead Details', null, Ext.MessageBox.ERROR);
				return;
			}
			
			
		}
		Helper.showProgressWin('Uploading...', 'Please wait...');
		Ext.Ajax.request({
			url : 'costGroupDetailController/importOverheadTypesData?eorId=' + me.lookupReference('eorCmbRef').getValue(),
			timeout : 360000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			jsonData : overheadDetailsList,
			success : function(response, opts) {
				try {
					if (response.responseText == 'Success') {
						Ext.MessageBox.hide();
						impStore.removeAll();
						me.parentViewController.onRefreshBtnClick();
						view.destroy();
					}  else if(response.responseText == 'duplicatesIgnored') {
						Ext.MessageBox.hide();
						Ext.Msg.alert('Status', 'Duplicate Records found during the import but ignored duplicate records.');
						impStore.removeAll();
						me.parentViewController.onRefreshBtnClick();
						view.destroy();
					} else if (response.responseText == 'invalidData') {
						Ext.MessageBox.hide();
						Ext.Msg.alert('Status', 'Invalid  Overhead Type found during the import but ignored records.');
						impStore.removeAll();
						me.parentViewController.onRefreshBtnClick();
						view.destroy();
					}
				} catch (ex) {
					// Hide the progress bar upon
					// success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
			},
			failure : function(response, eOpts) {
				Ext.MessageBox.hide();
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	onCancelClicked : function() {
		var me = this, view = me.getView();
		var importGrid = me.lookupReference('overHeadTypeImportGrid');
		var impStore = importGrid.getStore();
		impStore.removeAll();
		view.destroy();
	}
});