/*
 * meal penalty rule view controller
 * @author kshahu
 * */
Ext.define('CapsPay.view.adminview.rules.mprules.MPRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-mprules-viewctrl',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	formFieldValues : '',
	mpRuleDetailId : null,
	mpRuleMealId : null,
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me =  this;
			//Getting the current form object
			this.currentForm = this.lookupReference('mpRulesForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//Load effective dated rows combo store
			var mpRulesEffectiveDateComboStore = this.getStore('mpRulesEffectiveDateComboList');
			mpRulesEffectiveDateComboStore.getProxy().setExtraParams({
				mpRuleId : selectedRecord.get('mpRuleId')
			});
			mpRulesEffectiveDateComboStore.load();
			
			//load ot rule header detail 
			var mpRuleDetailStore = Helper.getStoreObject('mpRulesController/getMPRuleDetailList','CapsPay.model.rules.MPRules',{mpRuleId : selectedRecord.get('mpRuleId')},false);
			mpRuleDetailStore.load(function(records, operation,success) {
				if (success) {
					debugger;
					
					//write code here to populate the header detail 
					//this.formFieldValues = records;
					//me.mpRuleDetailId = null;
					//me.mpRuleMealId = null;
					//me.currentForm.loadRecord(records);
				}
			});
		
		}
	}
});
