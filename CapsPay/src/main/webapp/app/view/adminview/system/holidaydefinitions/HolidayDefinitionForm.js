/**
 * This is HolidayDefinition form
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.holidaydefinitions.HolidayDefinitionForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'system-holidaydefinitionform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	fieldDefaults : {
		labelSeparator : '',
		labelWidth : 100,
		anchor : '100%'
	},
	items : [
	/*hidden field is used to save/update/delete the form*/
	{
		fieldLabel : 'Holiday Definition Id',
		maxLength : 15,
		hidden : true,
		name : 'holidayDefinitionId'
	}, {
		fieldLabel : 'Update Count',
		maxLength : 15,
		hidden : true,
		value : '0',
		name : 'updateCount'
	},
	/*end*/
	{
		fieldLabel : 'Holiday Code',
		maxWidth : 250,
		maxLength : 20,
		name : 'holidayCode',
		allowBlank : false
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Holiday Name',
		maxWidth : 500,
		name : 'holidayName'
	}, {
		fieldLabel : 'Holiday Order',
		maxWidth : 150,
		maxLength : 5,
		name : 'holidayOrder'
	}, /*{
		fieldLabel : 'Holiday Group',
		maxWidth : 150,
		maxLength : 5,
		name : 'holidayGroup'
	},*/{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Holiday Group',
		bind : {
			store : '{holidayGroupComboList}'
		},
		valueField : 'holidayGroup',
		displayField : 'holidayGroup',
		queryMode : 'local',
		maxWidth : 150,
		name : 'holidayGroup'
	},
	{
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
	} 
	]
});