/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupations.OccupationCodeSearchWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-contractunionscheduleoccupations-occupationcodesearch-viewctrl',
	//requires : [ 'CapsPay.view.adminview.setup.costgroupdetails.CostCodeSearchWindow' ],
	// this property is used to populate the tracking key set data in parent page(cost group details)
	parentViewController : null,
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			//set the tracking key set data
			//this.parentViewController.trackingKeyData = selectedRecord;
//			this.parentViewController.lookupReference('contractUnionScheduleOccupationForm').loadRecord(selectedRecord);
			me.parentViewController.lookupReference('txtOccupationCode').setValue(selectedRecord.get('occupationCode'));
			me.parentViewController.lookupReference('txtDescription').setValue(selectedRecord.get('description'));
			// close the window
			me.getView().destroy();
		}
	},
	onEnterClick : function(button, e, options) {
    	if(e.getKey() == e.ENTER) { 
    		this.onOccupationCodeSearchBtnClick(button, e, options);
    	}
    },
	onOccupationCodeSearchBtnClick : function(btn) {
		var me = this;
		debugger;
		var occupationCodeCmb = me.lookupReference('occupationCodeSearchableFieldCmb').getValue();
		var txtOccupationCode = me.lookupReference('txtOccupationCode').getValue();
		var occupationCodeSearchStore = me.getStore('occupationCodeSearchList');
		var occupation = null;
		if (occupationCodeCmb == 'occ_code') {
			occupation = 'occ_code';
		} else {
			occupation = 'description';
		}
		
		if (occupation != null) {
			occupationCodeSearchStore.getProxy().setExtraParams({
				'occupationType' : occupation,
				'occupationCode' : txtOccupationCode
			});
			occupationCodeSearchStore.load(function(records,operation,success){
				if(success){
					if(occupationCodeSearchStore.getCount() == 0){
						Helper.showMessage('Error','No Occupation found for this criteria.',null,Ext.MessageBox.ERROR);
					}
				}
			});
		}
	}
});
