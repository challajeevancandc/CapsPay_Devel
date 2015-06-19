/**
 * this is the State Min Wage form of detail view
 * @author svangara
 */

Ext.define('CapsPay.view.system.stateminwages.StateMinWageForm',{
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'stateminwageform',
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
		name : 'IdstateMinWage'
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
		name : 'locState'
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
		name : 'locCode'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Min Wage',
		hideTrigger : true,
		maxLength : 9,
		anchor : '25%',
		name : 'MinWage'
	}, {
		xtype : 'datefield',
		fieldLabel : 'Effective Date',
		anchor : '30%',
		name : 'EffectiveDate'
	} ]

});