/**
 * This is location form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.system.location.LocationForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'system-locationform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 150
	},
	items : [
	/* hidden field value is used to save the form */
	{
		fieldLabel : 'IdLocation',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		name : 'id'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end */
	{
		fieldLabel : 'Loc Code',
		anchor : '40%',
		maxLength : 15,
		name : 'locCode'
	}, {
		fieldLabel : 'Loc Name',
		anchor : '60%',
		maxLength : 45,
		name : 'locName'
	}, {
		fieldLabel : 'Loc Local Tax Code',
		anchor : '40%',
		maxLength : 15,
		name : 'locLocalTaxCode'
	}, {
		fieldLabel : 'Address1',
		anchor : '60%',
		maxLength : 40,
		name : 'address1'
	}, {
		fieldLabel : 'City',
		anchor : '40%',
		maxLength : 20,
		name : 'city'
	}, {
		xtype : 'fieldcontainer',
		anchor : '80%',
		layout : 'hbox',
		items : [ {
			xtype : 'combo',
			fieldLabel : 'State',
			bind : {
				store : '{stateList}'
			},
			valueField : 'state',
			displayField : 'name',
			queryMode : 'local',
			// name : 'state',
			labelWidth : 150,
			width : '40%',
			name : 'locState',
			allowBlank : false
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Zip',
			width : '25%',
			padding : '0 0 0 15px',
			labelWidth : 30,
			maxLength : 8,
			minLength : 5,
			name : 'zip',
			allowBlank : false
		} ]
	}, {
		xtype : 'combo',
		fieldLabel : 'Country',
		allowBlank : false,
		forceSelection : true,
		bind : {
			store : '{countryList}'
		},
		valueField : 'iso',
		displayField : 'name',
		queryMode : 'local',
		anchor : '40%',
		name : 'country'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Hide On External Portal',
		anchor : '50%',
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isHideOnExternal'
	}, {
		xtype : 'displayfield',
		fieldLabel : 'Geocode',
		anchor : '50%',
		name : 'geocode'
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