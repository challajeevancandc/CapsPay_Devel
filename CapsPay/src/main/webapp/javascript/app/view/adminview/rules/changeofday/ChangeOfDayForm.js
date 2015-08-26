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
	fieldDefaults :{
		labelSeparator : ''
	},
	defaults : {
		labelWidth : 130,
		anchor : '100%'/*,
		maxWidth : 700*/
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'IdhgChangeOfDayRule',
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
		xtype : 'customtextfield',
		fieldLabel : 'Rule Name',
		allowBlank : false,
		maxLength : 45,
		maxWidth : 300,
		name : 'ruleName'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Description',
		allowBlank : false,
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
		fieldLabel : 'Effective Date',
		labelWidth : 130,
		layout : 'hbox',
		defaults : {
			padding : '0 0 0 10'
		},
		items : [ {
			xtype : 'datefield',
			width : '15%',
			maxWidth : 250,
			padding : '0 0 0 0',
			value : new Date(),
			format : Helper.getDefaultDateFormat(),
			name : 'effectiveDate'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			width : '15%',
			maxWidth : 250,
			// padding:'0 0 0 10',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			name : ''
		} ]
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
		maxLength : 9,
		maxWidth : 200,
		name : 'outTimeOfDay'
	},
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		items : [ {
			xtype : 'customnumberfield',
			fieldLabel : 'Elapsed Hours',
			labelWidth : 130,
			width : '30%',
			maxLength : 9,
			maxWidth : 200,
			name : 'elapsedHrs'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Condition',
			labelWidth : 60,
			width : '30%',
			maxWidth : 205,
			margin : '0 0 0 20px',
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
		selectOnFocus : true,
		fieldLabel : 'Process Option',
		allowBlank : false,
//		anchor : '70%',
		maxLength : 50,
		maxWidth : 425,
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
		maxLength : 9,
		maxWidth : 200,
		name : 'inTimeOfDay'
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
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
		} ]
	} ]
});