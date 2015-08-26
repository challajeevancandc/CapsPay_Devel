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
	fieldDefaults:{
		labelSeparator : '',
		labelWidth : 100,
		anchor : '100%'
	},
	items : [ {
		fieldLabel : 'Idstate Min Wage',
		maxLength : 45,
		//anchor : '10%',
		hidden : true,
		name : 'id'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'State',
		bind : {
			store : '{stateList}'
		},
		valueField : 'id',
		displayField : 'state',
		queryMode : 'local',
		maxWidth : 210,
		allowBlank : false ,
		name : 'stateCode'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Location',
		bind : {
			store : '{locationCodeList}'
		},
		valueField : 'id',
		displayField : 'locCode',
		queryMode : 'local',
		maxWidth : 210,
		name : 'idlocation'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Min Wage',
		//hideTrigger : true,
		decimalPrecision : 2,
		allowBlank : false ,
		maxLength : 9,
		maxWidth : 200,
		name : 'minWage'
	}, {
		xtype : 'datefield',
		fieldLabel : 'Effective Date',
		allowBlank : false ,
		format : Helper.getDefaultDateFormat(),
		value : new Date(),
		maxWidth : 210,
		name : 'effectiveDate'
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
	} 
	]

});