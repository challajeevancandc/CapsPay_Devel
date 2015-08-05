/**
 * Client - Client Benefit Group form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbenefitgroup.ClientBenefitGroupForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'client-clientbenefitgroupform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 120,
		anchor : '100%',
		maxWidth : 700
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Id Client Benefit Group',
		hidden : true,
		name : 'id'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		xtype : 'combo',
		fieldLabel : 'Benefit Group',
		bind : {
			store : '{benefitGroupList}'
		},
		listConfig : {
			minWidth : 300
		},
		maxWidth : 400,
		allowBlank : false,
		forceSelection : true,
		valueField : 'idBenefitGroup',
		displayField : 'benefitGroup',
		queryMode : 'local',
		name : 'benefitGroup'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Benefit Group Id',
		maxWidth : 250,
		maxLength : 50,
		allowBlank : false,
		name : 'benefitGroupId'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
		}, {
			xtype : 'tbspacer',
			width : 50
		}, {
			xtype : 'label',
			text : ' @ '
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			fieldLabel : '',
			name : 'updateDatetime'
		} ]
	} ]

});