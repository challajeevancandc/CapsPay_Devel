/**
 * Security - Role Detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.roles.RolesController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.security-roles-viewctrl'
	
	/*,onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...','Please wait...');
			var me =  this;
			// store consecutiveDayPayBandId
			this.securityRoleId = selectedRecord.get('securityRoleId');
			//Getting the current form object
			this.currentForm = this.lookupReference('RolesForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//Load effective dated rows combo store
			var securableStore = this.getStore('assignedPreviledgeListBasedUponRole');
			securableStore.getProxy().setExtraParams({
				consecutiveDayPayBandId : selectedRecord.get('securityRoleId')
			});
			consecDayPayBandEfectiveDateComboStore.load(function(records,operation,success){
				if(success){
					if(records.length > 0){
						me.lookupReference('effectiveDateList').setValue(consecDayPayBandEfectiveDateComboStore.first().data.effectiveDate);
						me.lookupReference('effectiveDate').setValue(new Date(consecDayPayBandEfectiveDateComboStore.first().data.effectiveDate));
					}
				}
			});
			
			//load consecutive day rule detail
			me.fetchConsecDayPayBandDetail(selectedRecord.get('securityRoleId'),null);
		}
	}*/
});
