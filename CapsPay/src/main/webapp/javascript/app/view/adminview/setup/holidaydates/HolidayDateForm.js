/**
 * setup - Holiday Date form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.holidaydates.HolidayDateForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-holidaydateform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
//		align : 'stretch',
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
		fieldLabel : 'IdHoliday Date',
		hidden : true,
		labelWidth : 180,
		name : 'id',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		labelWidth : 180,
		name : 'updateCount',
		anchor : '70%'
	}, 
	/* eof the hidden field */
	{
		xtype : 'datefield',
		fieldLabel : 'Holiday Date',
		labelWidth : 100,
		anchor : '40%',
		maxWidth : 210,
		format : Helper.getDefaultDateFormat(),
		name : 'holidayDate'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Holiday',
		maxLength : 128,
		maxWidth : 400,
		allowBlank : false,
		labelWidth : 100,
		bind : {
			store : '{holidayList}'
		},
		queryMode : 'local',
		forceSelection : true,
		valueField : 'holidayCode',
		displayField : 'holidayCode',
		name : 'holidayName',
		reference : 'holidayCmb',
		anchor : '70%',
		listeners : {
			change : 'onHolidaySelect'
		}
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Holiday Name',
		maxWidth : 400,
		labelWidth : 100,
		anchor : '70%',
		reference : 'holidayDescriptionCmb',
		name : 'holidayDescription'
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