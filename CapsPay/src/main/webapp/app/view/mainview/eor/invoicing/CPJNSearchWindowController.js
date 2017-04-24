/**
 * Main's eor - CPJN view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.CPJNSearchWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-invoicing-cpjnsearch-viewctrl',
	parentViewController : null,
	clientId : null,

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.parentViewController.lookupReference('txtclientProductionJobNumber').setValue(selectedRecord.get('productionJobNumber') + ' - ' + selectedRecord.get('productionJobNumberDescription'));
			me.parentViewController.lookupReference('txtClientProductionJobNumberId').setValue(selectedRecord.get('clientProductionJobNumberId'));
			// close the window
			me.getView().destroy();
		}
	},
	onEnterClick : function(button, e, options) {
		if (e.getKey() == e.ENTER) {
			this.onCPJNSearchBtnClick(button, e, options);
		}
	},
	onCPJNSearchBtnClick : function(btn) {
		var me = this;
		var cpjnCmb = me.lookupReference('cpjnSearchableFieldCmb').getValue();
		var txtclientProductionJobNumber = me.lookupReference('txtclientProductionJobNumber').getValue();
		var cpjnSearchStore = me.getStore('cpjnSearchList');
		if (cpjnCmb == 'productionJobNumber') {
			cpjnSearchStore.getProxy().setExtraParams({
				'productionJobNumber' : txtclientProductionJobNumber,
				'clientId' : me.clientId
			});
			cpjnSearchStore.load(function(records, operation, success) {
				if (success) {
					if (cpjnSearchStore.getCount() == 0) {
						Helper.showMessage('CPJN Search Results', 'This CPJN cannot be found.', null, Ext.MessageBox.ERROR);
					}
				}
			});
		} else if (cpjnCmb == 'productionJobNumberDescription') {
			cpjnSearchStore.getProxy().setExtraParams({
				'productionJobNumberDescription' : txtclientProductionJobNumber,
				'clientId' : me.clientId
			});
			cpjnSearchStore.load(function(records, operation, success) {
				if (success) {
					if (cpjnSearchStore.getCount() == 0) {
						Helper.showMessage('CPJN Search Results', 'This CPJN cannot be found.', null, Ext.MessageBox.ERROR);
					}
				}
			});
		}
	}
});
