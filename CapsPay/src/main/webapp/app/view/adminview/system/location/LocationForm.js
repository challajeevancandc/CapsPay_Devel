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
		layout : 'anchor'
	},
	fieldDefaults:{
		labelWidth : 150,
		anchor  : '100%',
		labelSeparator : ''
	},
	items : [
	/* hidden field value is used to save the form */
	{
		fieldLabel : 'Location Id',
		maxWidth : 420,
		maxLength : 15,
		hidden : true,
		value : 0,
		reference : 'locationIdHiddenfield',
		name : 'locationId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end */
	{
		fieldLabel : 'Loc Code',
		maxWidth : 300,
		maxLength : 15,
		allowBlank : false,
		reference : 'locationCodeField',
		name : 'locationCode'
	}, {
		fieldLabel : 'Loc Name',
		maxWidth : 420,
		maxLength : 45,
		allowBlank : false,
		name : 'locationName'
	}, {
		fieldLabel : 'Loc Local Tax Code',
		maxWidth : 300,
		maxLength : 15,
		name : 'locationLocalTaxCode'
	}, {
		fieldLabel : 'Address1',
		maxWidth : 420,
		maxLength : 40,
		name : 'address1'
	}, {
		fieldLabel : 'City',
		maxWidth : 420,
		maxLength : 20,
		name : 'city'
	}, {
		xtype : 'fieldcontainer',
		//anchor : '80%',
		layout : 'hbox',
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'State',
			bind : {
				store : '{stateComboList}'
			},
			valueField : 'state',
			displayField : 'name',
			queryMode : 'local',
			// name : 'state',
			labelWidth : 150,
			maxWidth : 300,
			width : '40%',
			tpl: Ext.create('Ext.XTemplate',
	                  '<tpl for=".">',
	                   '<div class="x-boundlist-item">',
	                     '{state} - {name}',
	                   '</div>',
	                  '</tpl>'
			),
			name : 'locationState',
			reference : 'stateCombo'//,
			//allowBlank : false
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Zip',
			width : '25%',
			maxWidth : 105,
			padding : '0 0 0 15',
			labelWidth : 30,
			maxLength : 10,
			name : 'zip',
			reference : 'txtZip'
		} ]
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Country',
		forceSelection : true,
		allowBlank : false,
		//value : 'US',
		bind : {
			store : '{countryList}'
		},
		valueField : 'iso',
		displayField : 'name',
		queryMode : 'local',
		maxWidth : 420,
		reference : 'countryCombo',
		name : 'country',
		listeners : {
			select : 'onCountrySelect'
		}
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Hide On External Portal',
		maxWidth : 300,
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isHideOnExternal'
	}, {
		xtype : 'displayfield',
		fieldLabel : 'Geocode',
		//anchor : '50%',
		name : 'geocode'
	},{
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