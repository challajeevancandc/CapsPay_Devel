/**
 * This is HolidayDefinition form
 * @author svangara
 */

Ext.define('CapsPay.view.system.holidaydefinitions.HolidayDefinitionForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'holidaydefinitionform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 150
	},
	fieldDefaults : {
		msgTarget : 'side',
		anchor : '100%',
	},
	items : [
	/*hidden field is used to save/update/delete the form*/
	{
		fieldLabel : 'Idholiday Def',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		name : 'id'
	}, {
		fieldLabel : 'Deleted',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		value : '0',
		name : 'deleted'
	}, {
		fieldLabel : 'Update Count',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		value : '0',
		name : 'updateCount'
	},
	/*end*/
	{
		fieldLabel : 'Holiday Code',
		anchor : '25%',
		maxLength : 20,
		name : 'holidayCode',
		allowBlank : false
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Holiday Name',
		anchor : '50%',
		//	    	   maxLength:45,
		name : 'holidayName'
	}, {
		fieldLabel : 'Holiday Order',
		anchor : '25%',
		maxLength : 5,
		name : 'holidayOrder'
	}, {
		fieldLabel : 'Holiday Group',
		anchor : '25%',
		maxLength : 5,
		name : 'holidayGroup'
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