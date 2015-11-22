/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.costgroupdetails.CostCodeSearchWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-costgroupdetails-costcodesearch-viewctrl',
	//requires : [ 'CapsPay.view.adminview.setup.costgroupdetails.CostCodeSearchWindow' ],
	// this property is used to populate the tracking key set data in parent page(cost group details)
	parentViewController : null,
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//set the tracking key set data
			//this.parentViewController.trackingKeyData = selectedRecord;
//			this.parentViewController.lookupReference('costCodeForm').loadRecord(selectedRecord);
			this.parentViewController.lookupReference('costCodeIdField').setValue(selectedRecord.get('costCodeId'));
			this.parentViewController.lookupReference('txtTk1Value').setValue(selectedRecord.get('tk1Value'));
			this.parentViewController.lookupReference('descriptionField').setValue(selectedRecord.get('description'));
			this.parentViewController.lookupReference('categoryTypeField').setValue(selectedRecord.get('categoryTypeId'));
			// close the window
			this.getView().destroy();
		}
	},
	
	onEnterClick : function(button, e, options) {
    	if(e.getKey() == e.ENTER) { 
    		this.onCostCodeSearchBtnClick(button, e, options);
    	}
    },
    
	onCostCodeSearchBtnClick : function(btn) {
		var txtTk1Value = this.lookupReference('txtTk1Value');
		var costCodeSearchStore = this.getStore('costCodeSearchList');
		
		//if (txtTk1Value) {
			costCodeSearchStore.getProxy().setExtraParams({
				'tk1Value' : txtTk1Value.getValue()
			});
			costCodeSearchStore.load();
		//}
	}
});
