/**
 * This is office form
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.offices.OfficeForm', {
	extend : 'CapsPay.view.common.CommonForm',
	requires : [ 'CapsPay.view.common.CommonForm',
			'CapsPay.view.common.CommonCombo' ],
	xtype : 'officeform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'textfield',
		layout : 'anchor',
		labelWidth : 150
	},
	items : [
	/*hidden field is used to save/update/delete the form*/
	{
		fieldLabel : 'IdOffice',
		anchor : '30%',
		maxLength : 15,
		hidden : true,
		name : 'id'
	}, {
		xtype : 'textfield',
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
	/*end hidden field*/
	{
		fieldLabel : 'Abrev',
		anchor : '30%',
		allowBlank : false,
		maxLength : 9,
		name : 'officeAbrev'
	}, {
		fieldLabel : 'Office Name',
		anchor : '60%',
		maxLength : 45,
		allowBlank : false,
		name : 'officeName'
	}, {
		fieldLabel : 'Line 1',
		anchor : '60%',
		maxLength : 45,
		name : 'line1'
	}, {
		fieldLabel : 'Line 2',
		anchor : '60%',
		maxLength : 45,
		name : 'line2'
	}, {
		fieldLabel : 'City',
		anchor : '60%',
		maxLength : 45,
		name : 'city'
	}, {
		xtype : 'fieldcontainer',
		anchor : '80%',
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
				minValue : 0, //prevents negative numbers
				// Remove spinner buttons, and arrow key and mouse wheel listeners
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				fieldLabel : 'Zip',
				maxLength : 9,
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
				//align:'stretch',
				pack : 'start'
			},
			margin : '0 0 0 10',
			defaults : {
				labelWidth : 60,
				anchor : '50%'
			},
			items : [ {
				xtype : 'textfield',
				fieldLabel : 'Phone',
				maxLength : 20,
				width : '50%',
				name : 'phone'
			}, {
				xtype : 'textfield',
				fieldLabel : 'Fax',
				maxLength : 20,
				name : 'fax'
			}, {
				xtype : 'textfield',
				fieldLabel : 'Email',
				maxLength : 35,
				name : 'email'
			} ]
		} ]
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Virtual Office',
		anchor : '40%',
		inputValue : 1,
		uncheckedValue : 0,
		name : 'virtualOffice'
	}, {
		xtype : 'textfield',
		fieldLabel : 'Check Memo',
		maxLength : 255,
		anchor : '60%',
		name : 'checkMemo'
	}

	]
});