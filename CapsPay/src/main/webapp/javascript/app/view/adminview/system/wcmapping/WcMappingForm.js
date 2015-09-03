/**
 * This is W/c Mapping form
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.wcmapping.WcMappingForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'system-wcmappingform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',

	},
	fieldDefaults : {
		labelWidth : 130,
		labelSeparator : '',
		anchor : '100%'
	},
	items : [ {
		fieldLabel : 'idaxWorkCompMapping',
		maxLength : 15,
		hidden : true,
		name : 'idaxWorkCompMapping'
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
		maxWidth : 250,
		name : 'state',
		allowBlank : false
	}, {
		fieldLabel : 'Am Wcomp Code',
		maxWidth : 250,
		maxLength : 15,
		name : 'amWcompCode'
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