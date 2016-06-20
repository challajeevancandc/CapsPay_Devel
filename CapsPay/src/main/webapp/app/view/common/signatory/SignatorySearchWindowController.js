/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.common.signatory.SignatorySearchWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.common-signatory-signatorysearch-viewctrl',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	parentViewController : null,
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.parentViewController.lookupReference('txtSignatoryNumber').setValue(selectedRecord.get('signatoryNumber'));
			// close the window
			me.getView().destroy();
		}
	},
	
	onRefreshBtnClick : function() {
		var me = this;
		var refreshBtn = me.lookupReference('refreshBtn');
		//disbale refresh button
		if(refreshBtn != undefined) {
			refreshBtn.disable();
		}
		me.lookupReference('signatorySearchGrid').getStore().removeAll();
		
		me.lookupReference('signatorySearchGrid').getStore().clearFilter();
		me.lookupReference('signatorySearchGrid').getStore().load(function(records, operation, success) {
			if(success) {
				//enable refresh button
				if(refreshBtn != undefined) {
					refreshBtn.enable();
				}	
			}
		});
	},
	
	initViewModel : function(viewModel) {
		var me = this;
		var refreshBtn = me.lookupReference('refreshBtn');
		//disbale refresh button
		if(refreshBtn != undefined) {
			refreshBtn.disable();
		}
		
		var store = viewModel.getStore('signatorySearchList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if(eorCmb){
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue()
			});
			store.load(function(records, operation, success) {
				if(success) {
					//enable refresh button
					if(refreshBtn != undefined) {
						refreshBtn.enable();
					}	
				}
			});
		}		
	}
});
