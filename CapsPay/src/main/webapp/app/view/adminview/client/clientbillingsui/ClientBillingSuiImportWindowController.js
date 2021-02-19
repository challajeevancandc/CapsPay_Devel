Ext.define('CapsPay.view.adminview.client.clientbillingsui.ClientBillingsuiImportWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.client-clientbillingsui-clientbillingsuiimportwindowcontroller-viewctrl',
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
			var importGrid = me.lookupReference('clientBillingSuiImportGrid');
			var impStore = importGrid.getStore();
			impStore.getProxy().setReader('file.xls');
			impStore.loadFile(file.getEl().down('input[type=file]').dom.files[0]);
		}
	},

	uploadTemplateFile : function() {
		var me = this, view = me.getView();
		var importGrid = me.lookupReference('clientBillingSuiImportGrid');
		var impStore = importGrid.getStore();
		var eorSuiList = [];
		for (var i = 0; i < impStore.getCount(); i++ ) {
			var record = impStore.getAt(i).getData();
			record.updateCount = 0;
			record.updateUser = Helper.getLoginData().securityUserId;
			record.eorId = me.lookupReference('eorIdRef').getValue();
			record.clientId = me.lookupReference('clientIdRef').getValue();
			eorSuiList.push(record);
		}
		Helper.showProgressWin('Uploading...', 'Please wait...');
		Ext.Ajax.request({
			url : 'clientbillingSuiController/importClientBillingSui',
			timeout : 360000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			jsonData : eorSuiList,
			success : function(response, opts) {
				try {
					if (response.responseText == 'success') {
						Ext.MessageBox.hide();
						impStore.removeAll();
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
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	onCancelClicked : function() {
		var me = this, view = me.getView();
		var importGrid = me.lookupReference('clientBillingSuiImportGrid');
		var impStore = importGrid.getStore();
		impStore.removeAll();
		view.destroy();

	}
});
