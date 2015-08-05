/**
 * this is the State Min Wage form of detail view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.stateminwages.StateMinWageForm',{
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'system-stateminwageform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	items : [ {
		fieldLabel : 'Idstate Min Wage',
		maxLength : 45,
		anchor : '10%',
		hidden : true,
		name : 'id'
	}, {
		xtype : 'combo',
		fieldLabel : 'State',
		bind : {
			store : '{stateList}'
		},
		valueField : 'id',
		displayField : 'state',
		queryMode : 'local',
		anchor : '20%',
		name : 'stateCode'
	}, {
		xtype : 'combo',
		fieldLabel : 'Location',
		bind : {
			store : '{locationCodeList}'
		},
		valueField : 'id',
		displayField : 'locCode',
		queryMode : 'local',
		anchor : '25%',
		name : 'idlocation'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Min Wage',
		hideTrigger : true,
		maxLength : 9,
		anchor : '25%',
		name : 'minWage'
	}, {
		xtype : 'datefield',
		fieldLabel : 'Effective Date',
		anchor : '30%',
		name : 'effectiveDate'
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