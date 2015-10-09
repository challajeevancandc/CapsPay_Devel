/**
 * setup-Union Holiday form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.unionholidays.UnionHolidayForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-unionholidayform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelWidth : 100,
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'UnionHoliday Id',
		hidden : true,
		labelWidth : 180,
		name : 'unionHolidayId',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		labelWidth : 180,
		name : 'updateCount',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'unionLocalId',
		hidden : true,
		labelWidth : 180,
		reference : 'txtUnionLocalId',
		name : 'unionLocalId',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Holiday',
		maxLength : 128,
		maxWidth : 400,
		allowBlank : false,
		labelWidth : 100,
		bind : {
			store : '{holidayComboList}'
		},
		listConfig : {
			minWidth : 300
		},
		queryMode : 'local',
		forceSelection : true,
		valueField : 'holidayDefinitionId',
		displayField : 'holidayCode',
		name : 'holidayDefinitionId',
		reference : 'cmbHolidayName',
		anchor : '70%'
	// listeners : {
	// change : 'onHolidaySelect'
	// }
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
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