Ext.define('CapsPay.view.mainview.eor.batchcoversheet.BatchCoverSheetController', {
	extend : 'Ext.app.ViewController',

	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.eor-batchcoversheet-viewctrl',
	batchId : null,
	updatedBy : null,

	initViewModel : function(viewModel) {
		var me = this;
		//setting read only for existing radio group fields
		me.lookupReference('payrollSource').setReadOnly(true);
		me.lookupReference('checkDelivery').setReadOnly(true);
		me.lookupReference('invoiceDelivery').setReadOnly(true);
		me.lookupReference('isNonUnionOnly').setReadOnly(true);
		me.lookupReference('isUploadFiles').setReadOnly(true);
		me.lookupReference('isLineNumbers').setReadOnly(true);
		me.lookupReference('usesSoftware').setReadOnly(true);
		me.lookupReference('isAcceptsNonUnionGuarantees').setReadOnly(true);
		me.lookupReference('officeAbbreviation').setReadOnly(true);
		
		me.lookupReference('batchCoverSheetSaveBtn').disable();
		me.lookupReference('batchCoverSheetRefreshBtn').disable();
		me.lookupReference('batchCoverSheetGenerateReportBtn').disable();
	},
	
	onEnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.onSearchBtnClick();
		}
	},
	
	onSearchBtnClick : function() {
		var me = this;
		if (Ext.isEmpty(me.lookupReference('batchSearchField').getValue())) {
			Helper.showMessage('Error', 'You must enter a batch in order to generate batch cover sheet', null, Ext.MessageBox.ERROR);
			return false;
		}
		me.batchId = me.lookupReference('batchSearchField').getValue();
		me.updatedBy = Helper.getLoginUserId();
		me.onRefreshBtnClick();
	},
	
	onClearBtnClick : function(btn) {
		var me = this;
		me.lookupReference('batchCoverSheetSaveBtn').disable();
		me.lookupReference('batchCoverSheetRefreshBtn').disable();
		me.lookupReference('batchCoverSheetGenerateReportBtn').disable();
		me.lookupReference('batchCoverSheetForm').reset();
	},
	
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('batchCoverSheetForm').reset();
		me.lookupReference('batchSearchField').setValue(me.batchId);
		var batchCoverSheetStore = me.getStore('getBatchCoverSheetData');
		batchCoverSheetStore.getProxy().setExtraParams({
			'batchId' : me.batchId,
			'updatedBy' : me.updatedBy
		});
		batchCoverSheetStore.load(function(records, operation, success) {
			if (success) {
				if (batchCoverSheetStore.getAt(0) != null) {
					me.lookupReference('batchCoverSheetForm').loadRecord(batchCoverSheetStore.getAt(0));
					me.lookupReference('batchCoverSheetSaveBtn').enable();
					me.lookupReference('batchCoverSheetRefreshBtn').enable();
					me.lookupReference('batchCoverSheetGenerateReportBtn').enable();
				} else {
					Helper.showMessage("Search completed", "You have entered Invalid Batch #", null, Ext.MessageBox.ERROR);
					return;
				}
			}
		});
	},
	
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('batchCoverSheetForm');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.updateUser = Helper.getLoginUserId();
		delete formFieldValues.batchSearchField;
		if (me.currentForm.isValid()) {
			me.saveFormDetails(me.currentForm, formFieldValues);
		} 		
	},
	
	saveFormDetails : function(currentForm, formValues){
		var me = this;
		// Validating form data
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 360000,
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						Helper.showMessage('Info', 'Batch Cover Sheet data has been updated successfully.', null, Ext.MessageBox.INFO);
						me.onRefreshBtnClick();
					}
				} catch (ex) {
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
	},
	
	onGenerateReportBtnClick : function(btn) {
		var me = this;
		var paramsObject = {
			batchId : me.batchId,
			updateUser : Helper.getLoginUserId(),
			isPDF : 0
		};
		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : 'submitReportController/batchCoverSheetReport',
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (result.reportAuditId) {
						var param = {
							auditReportId : result.reportAuditId,
							userId : Helper.getLoginUserId()
						};
						me.sendAjaxRequestforDisplaySubmitReport('submitReportController/displaySubmitReport', param);
						Ext.MessageBox.hide();
					}
				} catch (ex) {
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
	},
	
	sendAjaxRequestforDisplaySubmitReport : function(serviceUrl, paramsObject) {
		var me = this;
		window.open(serviceUrl + "?auditReportId=" + paramsObject.auditReportId + "&userId=" + paramsObject.userId, "_blank");
		return;
		var win = Ext.create('Ext.window.Window', {
			title : 'Reports',
			items : [{
				xtype : 'panel',
				layout : 'fit',
				id : 'reportPanel',
				height : '100%',
				width : '100%',
				html : '<iframe id="pdfiframe" name="pdfiframe" height="100%" width="100%" frameborder="0"/></iframe>'
			}]
		});
		win.show();
		me.PostToTarget(paramsObject, "pdfiframe", serviceUrl);
		return;
	}
});
