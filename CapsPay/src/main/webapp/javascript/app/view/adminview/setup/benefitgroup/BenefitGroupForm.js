/**
 * Admin's setup - Benefit Group form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.benefitgroup.BenefitGroupForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-benefitgroupform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 100
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'IdBenefit Group',
		hidden : true,
		name : 'id',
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
		anchor : '70%',
		maxWidth : 300,
		allowBlank : false,
		maxLength : 10,
		name : 'benefitGroup'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Description',
		anchor : '70%',
		allowBlank : false,
		maxLength : 40,
		maxWidth : 520,
		name : 'description'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Address 1',
		anchor : '70%',
		maxLength : 40,
		maxWidth : 520,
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
		name : 'city'
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '80%',
		defaults : {
			labelWidth : 100
		},
		items : [ {
			xtype : 'combo',
			fieldLabel : 'State',
			bind : {
				store : '{stateList}'
			},
			listConfig : {
				minWidth : 300
			},
			valueField : 'state',
			displayField : 'name',
			queryMode : 'local',
			width : '50%',
			maxWidth : 300,
			name : 'state'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Zip',
			margin : '0 0 0 20',
			maxWidth : 200,
			labelWidth : 60,
			maxLength : 10,
			width : '50%',
			name : 'zip'
		} ]
	}, {
		xtype : 'combo',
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
		name : 'country'
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '80%',
		defaults : {
			labelWidth : 100
		},
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Phone 1',
			width : '50%',
			maxWidth : 300,
			maxLength : 15,
			name : 'phone1'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Phone 2',
			margin : '0 0 0 20',
			labelWidth : 60,
			maxWidth : 200,
			maxLength : 15,
			width : '50%',
			name : 'phone2'
		} ]
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Fax',
		width : '50%',
		maxWidth : 300,
		maxLength : 20,
		name : 'fax'
	}, {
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
		// anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
		}, {
			xtype : 'tbspacer',
			width : 50
		}, {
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
	} ]
});