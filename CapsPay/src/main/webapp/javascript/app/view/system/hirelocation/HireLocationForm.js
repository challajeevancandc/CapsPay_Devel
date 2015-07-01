/**
 * This is hire location form
 * @author kshahu
 */

Ext.define('CapsPay.view.system.hirelocation.HireLocationForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'hirelocationform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 100
	},
	items : [

	/*hidden field is used to save/update/delete the form*/
	{
		fieldLabel : 'IdUnionJurisdiction',
		anchor : '40%',
		hidden : true,
		name : 'id'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		value : 0,
		name : 'updateCount'
	}, {
		fieldLabel : 'IsDeleted',
		hidden : true,
		value : 0,
		name : 'deleted'
	},
	/*end*/
	{
		fieldLabel : 'Code',
		anchor : '40%',
		maxLength : 15,
		allowBlank : false,
		name : 'hireLocationCode'
	}, {
		fieldLabel : 'Name',
		anchor : '60%',
		maxLength : 45,
		allowBlank : false,
		name : 'hireLocationName'
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
//		anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		},
		{
			xtype : 'tbspacer',
			width : 5
		}, 
		{
			xtype : 'displayfield',
			name : 'updateUser'
		},
		{
			xtype : 'tbspacer',
			width : 50
		}, 
		{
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
	}

	]
});