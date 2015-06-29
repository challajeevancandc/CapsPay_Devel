/**
 * This is SignatoryMaintenance form
 * @author svangara
 */

Ext.define('CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'signatorymaintenanceform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 120
	},
	items : [
		/*hidden field is used to save/update/delete the form*/
		{
			fieldLabel : 'idsalesperson',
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
		{
			fieldLabel : 'ideor',
			hidden : true,
			name : 'ideor'
		},
		/*end hidden field*/
	    {
            fieldLabel: 'Signatory #',
            width:250,
            name:'signatoryNumber'
        },
        {
            fieldLabel: 'Name',
            width: 450,
            name:'signatoryName'
        },
        {
            fieldLabel: 'Address',
            width: 350,
            name:'address1'
        },
        {
            xtype: 'fieldcontainer',
            layout: {
                type: 'hbox',
//                align: 'stretchmax',
                pack:'start'
            },
            defaults : {
        		xtype : 'customtextfield'
        	},
            items: [
                {
                	xtype:'displayfield',
                    fieldLabel: ''
                },
                {
                	xtype:'tbspacer',
                	width:125
                },
                {
                    fieldLabel: '',
                    width: 225,
                    name:'address2'
                }
            ]
        },
        {
            xtype: 'fieldcontainer',
            layout: {
                type: 'hbox',
                align: 'stretchmax',
                pack:'start'
            },
            defaults : {
        		xtype : 'customtextfield',
        		
        	},
            items: [
                {
                    fieldLabel: 'City',
                    width: 250,
                    labelWidth : 120,
                    name:'city'
                },
                {
                	xtype:'tbspacer',
                	width:30
                },
                {
                	fieldLabel: 'State',
                	width: 120,
                	labelWidth : 50,
                	name:'state'
                },
                {
                	xtype:'tbspacer',
                	width:20
                },
                {
                	xtype:'numberfield',
                    fieldLabel: 'Zip',
                    width: 120,
                    labelWidth : 40,
                    allowBlank:false,
                    minLength:5,
                    maxLength:8,
                    hideTrigger: true,
                    keyNavEnabled: false,
                    mouseWheelEnabled: false,
                    name:'zip'
                }
            ]
        },
        {
            fieldLabel: 'Country',
            width: 350,
            name:'country'
        },
        {
            xtype: 'fieldcontainer',
            layout: {
                type: 'hbox',
                align: 'stretchmax',
                pack:'start'
            },
            defaults : {
        		xtype : 'customtextfield',
        		
        	},
            items: [
                {
                	xtype:'numberfield',
                    fieldLabel: 'Phone',
                    width: 230,
                    labelWidth : 120,
                    hideTrigger: true,
                    keyNavEnabled: false,
                    mouseWheelEnabled: false,
                    name:'phone1'
                },
                {
                	xtype:'tbspacer',
                	width:30
                },
                {
                	xtype:'numberfield',
                	fieldLabel: 'Phone 2',
                	width: 170,
                	labelWidth : 60,
                	hideTrigger: true,
                    keyNavEnabled: false,
                    mouseWheelEnabled: false,
                	name:'phone2'
                },
                {
                	xtype:'tbspacer',
                	width:20
                },
                {
                	xtype:'numberfield',
                    fieldLabel: 'Fax',
                    width: 120,
                    labelWidth : 40,
                    hideTrigger: true,
                    keyNavEnabled: false,
                    mouseWheelEnabled: false,
                    name:'fax'
                }
            ]
        },
        {
            fieldLabel: 'E-mail',
            width: 350,
            vtype:'email',
            name:'email'
        },
        {
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
//			anchor : '80%',
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Last updated By'
			},{
				xtype : 'displayfield',
				name : 'updateUser'
			},
			{
				xtype : 'tbspacer',
				width : 80
			}, 
			{
				xtype : 'label',
				text : ' @ '
			}, {
				xtype : 'tbspacer',
				width : 2
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				name : 'updateDatetime'
			} ]
		}
	]
});