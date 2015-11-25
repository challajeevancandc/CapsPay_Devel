Ext.define('CapsPay.store.SystemSecurityQuestion', {
    extend: 'Ext.data.Store',

    alias: 'store.systemSecurityQuestion',

    fields: [
        'securityQuestionId', 'securityQuestion'
    ],
    autoLoad: true,
    proxy : {
		type : 'ajax',
		url : 'changePasswordController/getSystemSecurityQuestionList',
		reader : {
			type : 'json',
			rootProperty : ''
		}
	}
});
