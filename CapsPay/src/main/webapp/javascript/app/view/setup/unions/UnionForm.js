/**
 * This is union form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.unions.UnionForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'unionform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 150
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		fieldLabel : 'idunionlocal',
		anchor : '30%',
		maxLength : 15,
		hidden : true,
		name : 'id'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'IsDeleted',
		hidden : true,
		labelWidth : 180,
		name : 'deleted',
		anchor : '70%'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end hidden field */
	{
		fieldLabel : 'Union Id',
		anchor : '30%',
		allowBlank : false,
		maxLength : 20,
		name : 'unionId'
	}, {
		fieldLabel : 'Description',
		anchor : '60%',
		maxLength : 250,
		allowBlank : false,
		name : 'description'
	}, {
		fieldLabel : 'Parent Union',
		anchor : '60%',
		maxLength : 45,
		name : 'parentUnion'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Non-Union',
		anchor : '60%',
		name : 'nonUnion'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Allow Premium Overtime',
		anchor : '60%',
		name : 'allowPremiumOT'
	}, {
		fieldLabel : 'Address 1',
		anchor : '60%',
		maxLength : 45,
		name : 'address1'
	}, {
		fieldLabel : 'Address 2',
		anchor : '60%',
		maxLength : 45,
		name : 'address2'
	}, {
		fieldLabel : 'City',
		anchor : '60%',
		maxLength : 20,
		name : 'city'
	}, {
		xtype : 'fieldcontainer',
		anchor : '60%',
		layout : 'column',
		items : [ {
			columnWidth : .5,
			xtype : 'container',
			defaults : {
				labelWidth : 150
			},
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [ {
				xtype : 'combo',
				fieldLabel : 'State',
				bind : {
					store : '{stateList}'
				},
				valueField : 'state',
				displayField : 'name',
				queryMode : 'local',
				name : 'state'
			}, {
				xtype : 'numberfield',
				minValue : 0, // prevents negative numbers
				// Remove spinner buttons, and arrow key and mouse wheel
				// listeners
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				fieldLabel : 'Zip',
				maxLength : 10,
				allowBlank : false,
				name : 'zip'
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
				name : 'country'
			} ]
		}, {
			columnWidth : .5,
			xtype : 'container',
			layout : {
				type : 'anchor',
				// align:'stretch',
				pack : 'start'
			},
			margin : '0 0 0 20',
			defaults : {
				labelWidth : 60,
				anchor : '100%'
			},
			items : [ {
				xtype : 'customtextfield',
				fieldLabel : 'Phone 1',
				maxLength : 20,
				// width : '50%',
				name : 'phone1'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Phone 2',
				maxLength : 20,
				width : '50%',
				name : 'phone2'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Fax',
				maxLength : 20,
				name : 'fax'
			} ]
		} ]
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Email',
		maxLength : 90,
		anchor : '60%',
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
	}

	]
});