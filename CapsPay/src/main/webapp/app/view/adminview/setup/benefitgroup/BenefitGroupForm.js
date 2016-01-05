/**
 * Admin's setup - Benefit Group form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.benefitgroup.BenefitGroupForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-benefitgroupform',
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
		fieldLabel : 'BenefitGroupId',
		hidden : true,
		name : 'benefitGroupId',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Benefit Group',
		vtype : 'spaceNotAllowed',
		anchor : '70%',
		maxWidth : 300,
		allowBlank : false,
		maxLength : 10,
		name : 'benefitGroup'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Description',
		vtype : 'spaceNotAllowed',
		anchor : '70%',
		maxWidth : 520,
		allowBlank : false,
		maxLength : 40,
		name : 'description'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Address 1',
		anchor : '70%',
		maxLength : 40,
		maxWidth : 520,
		reference : 'address1Field',
		name : 'address1'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Address 2',
		anchor : '70%',
		maxLength : 40,
		maxWidth : 520,
		name : 'address2'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'City',
		anchor : '70%',
		maxLength : 20,
		maxWidth : 300,
		reference : 'cityField',
		name : 'city'
	}, {
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		anchor : '80%',
		defaults : {
			labelWidth : 100
		},
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'State',
			bind : {
				store : '{stateComboList}'
			},
			listConfig : {
				minWidth : 300
			},
			valueField : 'state',
			displayField : 'name',
			queryMode : 'local',
			width : '50%',
			maxWidth : 300,
			reference : 'stateCombo',
			forceSelection : true,
			tpl: Ext.create('Ext.XTemplate',
	                  '<tpl for=".">',
	                   '<div class="x-boundlist-item">',
	                     '{state} - {name}',
	                   '</div>',
	                  '</tpl>'
			),
			name : 'state'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Zip',
			margin : '0 0 0 20',
			maxWidth : 200,
			labelWidth : 60,
			maxLength : 10,
			width : '50%',
			reference : 'txtZip',
			name : 'zip'
		} ]
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Country',
		bind : {
			store : '{countryList}'
		},
		listConfig : {
			minWidth : 300
		},
		valueField : 'iso',
		displayField : 'name',
		queryMode : 'local',
		width : '50%',
		maxWidth : 300,
		reference : 'countryCombo',
		forceSelection : true,
		name : 'country',
		listeners : {
			select : 'onCountrySelect'
		}
	}, {
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		anchor : '80%',
		defaults : {
			labelWidth : 100
		},
		items : [ {
			xtype : 'numberfield',
			fieldLabel : 'Phone 1',
			width : '50%',
			maxWidth : 300,
			maxLength : 15,
			name : 'phone1',
			minValue: 0,
			hideTrigger: true,
			keyNavEnabled: false,
			mouseWheelEnabled: false
		}/*, {
			xtype : 'customtextfield',
			fieldLabel : 'Phone 2',
			margin : '0 0 0 20',
			labelWidth : 60,
			maxWidth : 200,
			maxLength : 15,
			width : '50%',
			name : 'phone2'
		}*/ ]
	}, /*{
		xtype : 'customtextfield',
		fieldLabel : 'Fax',
		width : '50%',
		maxWidth : 300,
		maxLength : 20,
		name : 'fax'
	},*/ {
		xtype : 'customtextfield',
		fieldLabel : 'Email',
		width : '50%',
		maxWidth : 520,
		maxLength : 40,
		name : 'email'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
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
		} ]
	} ]
});