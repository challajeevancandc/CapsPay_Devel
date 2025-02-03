/**
 * This is location form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectlocations.ProjectLocationsForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm', 'CapsPay.view.common.CustomCombo'],
	xtype : 'project-projectlocationsform',
	isAddAllLocationsBtn : true,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	fieldDefaults : {
		labelWidth : 150,
		anchor : '100%',
		labelSeparator : ''
	},
	items : [
	/* hidden field value is used to save the form */
	{
		fieldLabel : 'Project Location Id',
		maxWidth : 420,
		maxLength : 15,
		hidden : true,
		value : 0,
		name : 'projectLocationId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},{
		xtype : 'customtextfield',
		fieldLabel : 'batchUse',
		hidden : true,
		name : 'batchUse',
		reference : 'batchUseRef'
	},{
			xtype : 'customtextfield',
			fieldLabel : 'source',
			hidden : true,
			name : 'source',
			reference : 'source'
	},
	/* end */
	{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Location Code',
		maxWidth : 420,
		bind : {
			store : '{locationComboList}'
		},
		listConfig : {
			minWidth : 300
		},
		valueField : 'locationId',
		displayField : 'locationName',
		queryMode : 'local',
		forceSelection : true,
		allowBlank : false,
		reference : 'locationCmb',
		name : 'locationId',
		listeners : {
			select : 'onLocationCodeSelect'
		}
	}, {
		fieldLabel : 'Loc Name',
		editable : false,
		name : 'locationName',
		reference : 'txtLocationName',
		maxWidth : 420,
		maxLength : 45,
		name : 'locationName'
	}, {
		fieldLabel : 'Address1',
		maxWidth : 420,
		maxLength : 40,
		name : 'address1'
	}, {
		fieldLabel : 'City',
		maxWidth : 420,
		maxLength : 20,
		reference : 'txtCity',
		name : 'city'
	}, {
		xtype : 'fieldcontainer',
		// anchor : '80%',
		layout : 'hbox',
		items : [{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'State',
			bind : {
				store : '{stateComboList}'
			},
			listConfig : {
				minWidth : 300
			},
			labelWidth : 150,
			maxWidth : 300,
			width : '40%',
			valueField : 'state',
			displayField : 'state',
			tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{state} - {name}', '</div>', '</tpl>'),
			queryMode : 'local',
			reference : 'cmbState',
			name : 'state'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Zip',
			width : '25%',
			maxWidth : 105,
			padding : '0 0 0 15',
			labelWidth : 30,
			maxLength : 10,
			// minLength : 5,
			name : 'zip',
			reference : 'txtZip'
		}]
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Country',
		forceSelection : true,
		value : 'US',
		bind : {
			store : '{countryList}'
		},
		valueField : 'iso',
		displayField : 'name',
		queryMode : 'local',
		maxWidth : 420,
		reference : 'cmbCountry',
		name : 'country',
		listeners : {
			select : 'onCountrySelect'
		}
	}, {
		xtype : 'displayfield',
		fieldLabel : 'Geocode',
		reference : 'geoCodeField',
		// anchor : '50%',
		name : 'geocode'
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
	}]
});