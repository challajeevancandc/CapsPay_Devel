/**
 * This is hire location form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.system.hirelocation.HireLocationForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'system-hirelocationform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	layout : 'anchor',
	fieldDefaults : {
		labelSeparator : '',
		labelWidth : 100,
		anchor : '100%'
	},
	items : [

	/* hidden field is used to save/update/delete the form */
	{
		fieldLabel : 'IdUnionJurisdiction',
		// anchor : '40%',
		hidden : true,
		name : 'hireLocationId'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		value : 0,
		name : 'updateCount'
	},
	/* end */
	{
		fieldLabel : 'Code',
		// anchor : '40%',
		maxWidth : 200,
		maxLength : 20,
		allowBlank : false,
		name : 'hireLocationCode'
	}, {
		fieldLabel : 'Name',
		// anchor : '60%',
		maxWidth : 400,
		maxLength : 50,
		allowBlank : false,
		name : 'hireLocationName'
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