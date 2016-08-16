/**
 * This is W/c Type form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.wctypes.WcTypeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'system-wctypeform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	fieldDefaults : {
		anchor : '100%',
		labelWidth : 130,
		labelSeparator : ''
	},
	items : [
	/* hidden field value is used to save the form */
	{
		fieldLabel : 'WorkersCompensationId',
		maxLength : 15,
		hidden : true,
		name : 'workersCompensationId'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		value : 0,
		name : 'updateCount'
	},

	/* end */
	{
		fieldLabel : 'Work Comp Type',
		maxWidth : 350,
		maxLength : 20,
		allowBlank : false,
		name : 'workersCompensationType'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Description',
		maxWidth : 700,
		maxLength : 255,
		allowBlank : false,
		name : 'description'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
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
		}]
	}

	]
});