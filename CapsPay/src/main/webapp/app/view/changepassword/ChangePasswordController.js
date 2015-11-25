/**
 * Change Password Controller
 * @author svangara
 */


Ext.define('CapsPay.view.changepassword.ChangePasswordController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.changepassword',
    
	onCancelButtonClick : function() {
		var me = this;
		me.getView().destroy();
		// Add the Change Password
		Ext.widget('login');
	},
	onPasswordChangeClick : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('resetPasswordFields').show();
		} else {
			me.lookupReference('resetPasswordFields').hide();
		}
	},
	
	onSetupSecurityQuestionsClick : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('securityQuestionFields').show();
		} else {
			me.lookupReference('securityQuestionFields').hide();
		}
	}

});