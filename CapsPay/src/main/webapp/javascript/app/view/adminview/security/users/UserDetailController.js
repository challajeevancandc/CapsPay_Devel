/**
 * Security - User Detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.users.UserDetailController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.security-userdetail-viewctrl',

	onClientChecked : function(checkbox, newValue, oldValue, eOpts) {
		debugger;
		var clientCmb = Ext.ComponentQuery.query('#clientCmbId')[0];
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
