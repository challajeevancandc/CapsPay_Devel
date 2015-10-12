Ext.define('CapsPay.view.adminview.rules.otruleassignment.OtRuleAssignmentController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-otruleassignment-viewctrl',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	onContractNameSelect : function(cmb, rec, eOpts) {
		var store = this.getStore('otRuleAssignmentList');
		// load store based upon contract
		Helper.getStoreRecordsBasedUponId(store, cmb);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},
	
	onContractUnionSelect : function(cmb, rec, eOpts){
		//load the schedule combo
		
		//load workzone combo
	}
});
