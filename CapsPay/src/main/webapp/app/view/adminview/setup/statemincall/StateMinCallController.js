/**
 * This is State Minimum Call view controller
 * 
 * @author varun.malempati
 */
Ext.define('CapsPay.view.adminview.setup.statemincall.StateMinCallController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.setup-statemincall-viewctrl',

	onUnionLocalSelect : function(cmb, rec, eOpts) {
		var me = this;
		var unionLocalCmb = me.lookupReference('statemincallunionLocalIdcmb');
		var store = me.getStore('setupStateMinCall');

		if (unionLocalCmb.getValue()) {
			// To get state minimum call list based on UnionLocalId
			store.getProxy().setExtraParams({
				'unionLocalId' : unionLocalCmb.getValue()
			});
			store.load();
		}
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('stateMinCallForm');
		this.currentGrid = this.lookupReference('stateMinCallGrid');
		var unionLocalCmb = this.lookupReference('statemincallunionLocalIdcmb');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.locationCode = this.lookupReference('locationCmb').getRawValue();
		formFieldValues.unionLocalId = unionLocalCmb.getValue();
		if (formFieldValues.unionLocalId == null || formFieldValues.unionLocalId == ""){
        			Ext.Msg.alert('Error', "Please Select Union Local");
        			return;
        		}
        		else{
		if (this.currentForm.isValid()) {
			if (formFieldValues.stateMinCallId != null && formFieldValues.stateMinCallId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
		}
	},
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.lookupReference('statemincallunionLocalIdcmb').setValue(selectedRecord.get('unionLocalId'));
			this.currentForm = this.lookupReference(this.getView().formReference);
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
		}
	}
});
