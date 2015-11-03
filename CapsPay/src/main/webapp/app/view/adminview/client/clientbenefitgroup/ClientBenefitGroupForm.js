/**
 * Client - Client Benefit Group form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbenefitgroup.ClientBenefitGroupForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'client-clientbenefitgroupform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelWidth : 120,
		anchor : '100%',
		labelSeparator : ''
	},
	defaults : {
		
		maxWidth : 700
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Client Benefit Group Id',
		hidden : true,
		name : 'clientBenefitGroupId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Benefit Group',
		bind : {
			store : '{benefitGroupComboList}'
		},
		listConfig : {
			minWidth : 300
		},
		maxWidth : 400,
		allowBlank : false,
		forceSelection : true,
		valueField : 'benefitGroupId',
		displayField : 'benefitGroup',
		queryMode : 'local',
		reference : 'benefitGroupCmb',
		name : 'benefitGroupId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Benefit Group Id',
		maxWidth : 250,
		maxLength : 50,
		allowBlank : true,
		name : 'benefitGrpId'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'userId'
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
		} ]
	} ]

});