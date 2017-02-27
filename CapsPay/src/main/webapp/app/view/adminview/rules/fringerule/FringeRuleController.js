/**
 * Admin's rules - Fringe Rule view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringerule.FringeRuleController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-fringerule-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	/* function to provide the duplicate functionality */
	onDuplicateBtnClick : function(btn) {
		var me = this;
		var formFieldValues = '';
		// prepare request object
		formFieldValues = me.lookupReference('fringeRuleForm').getForm().getValues();
		// get the form values
		var copyRuleName = formFieldValues.fringeCode + " - Copy";
		formFieldValues.fringeCode = copyRuleName;
		formFieldValues.originalFringeRuleId = formFieldValues.fringeRuleId;
		formFieldValues.fringeRuleId = null;
		formFieldValues.deleted = 0;
		formFieldValues.isDuplicate = 1;

		// code to copy record
		me.showConfirmation('Confirm that you want to copy this row to "' + copyRuleName + '"?', 'Confirm', Helper.COPY_OPERATION, me.lookupReference('fringeRuleGrid'), me.lookupReference('fringeRuleForm').getForm(), formFieldValues, true);
	},

	// Common code to display the confirmation message before submision of form
	showConfirmation : function(confirmationMsg, title, operation, currentGrid, currentForm, formFieldValues, isGridListRefresh) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// Showing the progress bar
					me.showProgressWindow('Updating, please wait...', 'Updating...');
					// submiting the record
					me.submitFormDetails(operation, currentGrid, currentForm, formFieldValues, isGridListRefresh);
				} else {
					return;
				}
			}
		});
	}
});
