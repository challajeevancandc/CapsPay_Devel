/**
 * This is Work Zone form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workzones.WorkZoneForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'system-workzoneform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	fieldDefaults : {
		labelSeparator : '',
		labelWidth : 150,
		anchor : '100%'
	},
	items : [
	/* hidden field value is used to save the form */
	{
		fieldLabel : 'Work Zone Id',
		maxLength : 15,
		hidden : true,
		name : 'workZoneId'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		value : 0,
		name : 'updateCount'
	},
	/* end */
	{
		fieldLabel : 'Work Zone shown in list',
		allowBlank : false,
		maxWidth : 300,
		maxLength : 20,
		name : 'workZoneDescription'
	}, {
		fieldLabel : 'Internal work zone code',
		allowBlank : false,
		maxWidth : 300,
		maxLength : 20,
		name : 'workZone'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Sort Order',
		allowBlank : false,
		maxWidth : 200,
		minValue : 0,
		hideTrigger : true,
		keyNavEnabled : false,
		mouseWheelEnabled : false,
		maxLength : 4,
		name : 'workZoneOrder'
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