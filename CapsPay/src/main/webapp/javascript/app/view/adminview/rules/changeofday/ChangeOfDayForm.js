/**
 * Admin's rules - Change Of Day form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.changeofday.ChangeOfDayForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-changeofdayform',
	bodyPadding : '10 10 20 10',
	autoScroll : true,
	isDuplicateBtn:true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 130
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'IdhgChangeOfDayRule',
		hidden : true,
		name : 'id',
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
		fieldLabel : 'Rule Name',
		allowBlank : false,
		anchor : '70%',
		maxLength : 45,
		maxWidth : 300,
		name : 'ruleName'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Description',
		allowBlank : false,
		anchor : '70%',
		maxWidth : 500,
		maxLength : 255,
		name : 'description'
	},{
		xtype : 'checkbox',
		fieldLabel : 'Is Active',
		allowBlank : false,
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isActive'
	},
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {
			labelWidth : 130
		},
		items : [ {
			xtype : 'datefield',
			fieldLabel : 'Effective Date',
			width : '30%',
			maxWidth : 250,
			value : new Date(),
			format : Helper.getDefaultDateFormat(),
			name : 'effectiveDate'
		}, {
			xtype : 'combo',
			width : '30%',
			maxWidth : 130,
			margin : '0 0 0 10px',
			name : 'effectiveDate1'
		}
		]
	},
	{
		xtype : 'checkbox',
		fieldLabel : 'Change Out (of Day)',
		allowBlank : false,
		inputValue : 1,
		uncheckedValue : 0,
		name : 'changeOut'
	},
	{
		xtype : 'customnumberfield',
		fieldLabel : 'Out Time Of Day',
		allowBlank : false,
		anchor : '70%',
		maxLength : 9,
		maxWidth : 200,
		name : 'outTimeOfDay'
	},
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		items : [ {
			xtype : 'customnumberfield',
			fieldLabel : 'Elapsed Hours',
			labelWidth : 130,
			width : '30%',
			maxLength : 9,
			maxWidth : 250,
			name : 'elapsedHrs'
		}, {
			xtype : 'combo',
			fieldLabel : 'Condition',
			width : '25%',
			maxWidth : 350,
			margin : '0 0 0 10px',
			valueField : 'hrsCondition',
			displayField : 'hrsConditionDesc',
			queryMode : 'local',
			 listConfig : {
			 minWidth : 300
			 },
			bind : {
				store : '{elapsedHrConditionList}'
			},
			name : 'elapsedHrsCondition'
		}
		]
	},
	{
		xtype : 'combo',
		fieldLabel : 'Process Option',
		allowBlank : false,
		anchor : '70%',
		maxLength : 50,
		maxWidth : 300,
		valueField : 'processOption',
		displayField : 'processOptionDesc',
		queryMode : 'local',
		 listConfig : {
		 minWidth : 300
		 },
		bind : {
			store : '{processOptionList}'
		},
		name : 'processOption'
	},
	{
		xtype : 'checkbox',
		fieldLabel : 'Change Into (Day)',
		allowBlank : false,
		inputValue : 1,
		uncheckedValue : 0,
		name : 'changeInto'
	},
	{
		xtype : 'customnumberfield',
		fieldLabel : 'In Time Of Day',
		allowBlank : false,
		anchor : '70%',
		maxLength : 9,
		maxWidth : 200,
		name : 'inTimeOfDay'
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		// anchor : '80%',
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