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
	
	initViewModel : function(viewModel) {
		var store = viewModel.getStore('signatorySearchList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if(eorCmb){
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue()
			});
			store.load();
		}		
	}
});
