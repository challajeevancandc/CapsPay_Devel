/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.rules.fringerulelines.VendorSearchWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-fringerulelines-vendorsearch-viewctrl',
	parentViewController : null,
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			this.parentViewController.lookupReference('fringeRuleLinesForm').loadRecord(selectedRecord);
			this.parentViewController.lookupReference('txtVendorNumber').setValue(selectedRecord.get('vendorNumber'));
			this.parentViewController.lookupReference('txtVendorName').setValue(selectedRecord.get('vendorName'));
			// close the window
			this.getView().destroy();
		}
	},
	
	onVendorSearchBtnClick : function(btn) {
		var vendorCmb = this.lookupReference('vendorSearchableFieldCmb').getValue();
		var txtVendor = this.lookupReference('txtVendorNumber').getValue();
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var vendorSearchStore = this.getStore('vendorSearchList');
		debugger;
		if (txtVendor == "") {
			vendorSearchStore.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue()
			});
		vendorSearchStore.load();
		} else if (vendorCmb == 'amVendorNo') {
			vendorSearchStore.getProxy().setExtraParams({
					'vendorNumber' : txtVendor,
					'eorId' : eorCmb.getValue()
				});
			vendorSearchStore.load();
		} else if (vendorCmb == 'vendorName') {
			vendorSearchStore.getProxy().setExtraParams({
				'vendorName' : txtVendor,
				'eorId' : eorCmb.getValue()
			});
			vendorSearchStore.load();
		}
	}
});
