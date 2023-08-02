/**
 * Admin's setup - Contract Union Schedule Occupation form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.ClientNotAllowedTitles.ClientNotAllowedTitlesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'setup-clientnotallowedtitlesform',
	//isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : '5 0 5 10',
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	fieldDefaults : {
		labelWidth : 150,
		labelSeparator : ''
	},
	items : [{
				xtype : 'checkbox',
				fieldLabel : 'Not Allowed For Corp ?',
				inputValue : 'Yes',
				uncheckedValue : 'No',
				name : 'isNotAllowedForCorp',
				reference:'isNotAllowedForCorp',
				maxWidth : 300
	}]
});