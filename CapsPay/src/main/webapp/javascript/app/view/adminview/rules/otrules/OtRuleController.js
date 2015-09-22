Ext.define('CapsPay.view.adminview.rules.otrules.OtRuleController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-otrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me =  this;
			//Getting the current form object
			this.currentForm = this.lookupReference('otRulesForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//Load effective dated rows combo store
			var otRuleEffectiveDateComboStore = this.getStore('otRuleEffectiveDateComboList');
			otRuleEffectiveDateComboStore.getProxy().setExtraParams({
				otRuleId : selectedRecord.get('otRuleId')
			});
			otRuleEffectiveDateComboStore.load();
			
			//load ot rule header detail 
			var otRuleHeaderDetailStore = Helper.getStoreObject('otRulesController/getOtRuleHeaderDetails','CapsPay.model.rules.OtRule',{otRuleId : selectedRecord.get('otRuleId')},false);
			otRuleHeaderDetailStore.load(function(records, operation,success) {
				if (success) {
					debugger;
					
					//write code here to populate the header detail 
					//me.currentForm.loadRecord(records);
				}
			});
		
		}
	},
	//saving/updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('otRulesForm');
		this.currentGrid = this.lookupReference('otRulesGrid');
		var formFieldValues = this.currentForm.getValues();
		// update the record
		if (formFieldValues.otRuleId != null && formFieldValues.otRuleId != '') { 
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	
	}
});
