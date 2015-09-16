/**
 * Security - User Detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.users.UsersController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.security-users-viewctrl',

	onClientChecked : function(checkbox, newValue, oldValue, eOpts) {
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		if (newValue) {
			this.lookupReference('refClient').setValue(clientCmb.getRawValue());
		} else {
			this.lookupReference('refClient').setValue("");
		}

	},

	onResetPasswordBtnClick : function(btn) {
		// reset password code willcome here
	}
});
