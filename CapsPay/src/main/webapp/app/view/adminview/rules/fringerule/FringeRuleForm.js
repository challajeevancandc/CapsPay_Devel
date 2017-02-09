/**
 * Admin's rules - Fringe Rule form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringerule.FringeRuleForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'rules-fringeruleform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	isDuplicateBtn : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 130
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Id FringeRule',
		hidden : true,
		name : 'fringeRuleId',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Fringe Code',
		allowBlank : false,
		anchor : '70%',
		maxLength : 50,
		maxWidth : 300,
		name : 'fringeCode'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Fringe Description',
		allowBlank : false,
		anchor : '70%',
		maxWidth : 500,
		maxLength : 255,
		name : 'fringeDescription'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			labelWidth : 130,
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		}]
	}]
});