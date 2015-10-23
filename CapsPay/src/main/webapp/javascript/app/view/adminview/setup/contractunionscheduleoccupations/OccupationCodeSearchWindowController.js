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
		if (selectedRecord != undefined) {
			//set the tracking key set data
			//this.parentViewController.trackingKeyData = selectedRecord;
			this.parentViewController.lookupReference('contractUnionScheduleOccupationForm').loadRecord(selectedRecord);
			this.parentViewController.lookupReference('txtOccupationCode').setValue(selectedRecord.get('occupationCode'));
			this.parentViewController.lookupReference('txtDescription').setValue(selectedRecord.get('description'));
			// close the window
			this.getView().destroy();
		}
	},
	
	onOccupationCodeSearchBtnClick : function(btn) {
		var occupationCodeCmb = this.lookupReference('occupationCodeSearchableFieldCmb').getValue();
		var txtOccupationCode = this.lookupReference('txtOccupationCode').getValue();
		var occupationCodeSearchStore = this.getStore('occupationCodeSearchList');
		debugger;
		if (txtOccupationCode == "") {
			occupationCodeSearchStore.getProxy().setExtraParams({
//				'occupationCode' : txtOccupationCode
			});
			occupationCodeSearchStore.load();
		} else if (occupationCodeCmb == 'OCCCode') {
			occupationCodeSearchStore.getProxy().setExtraParams({
					'occupationCode' : txtOccupationCode
				});
			occupationCodeSearchStore.load();
		} else if (occupationCodeCmb == 'Description') {
			vendorSearchStore.getProxy().setExtraParams({
				'description' : txtOccupationCode
			});
			vendorSearchStore.load();
		}
	}
});
