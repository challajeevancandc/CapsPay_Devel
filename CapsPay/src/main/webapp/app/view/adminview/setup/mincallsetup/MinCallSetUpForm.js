/**
 * This is contract union form view
 *
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.mincallsetup.MinCallSetUpForm', {
    extend: 'CapsPay.view.common.CustomForm',
    requires: ['CapsPay.view.common.CustomForm', 'CapsPay.view.common.CustomCombo'],
    xtype: 'setup-mincallsetupform',
    isDuplicateBtn: false,
    autoScroll: true,
    bodyPadding: '5 0 5 10',
    layout: 'anchor',
    defaults: {
        xtype: 'customtextfield',
        anchor: '100%'
    },
    fieldDefaults: {
        labelWidth: 150,
        labelSeparator: ''
    },
    items: [
        /* hidden field is used to save/update/delete the form */
        {
            fieldLabel: 'RV Rule Assignment Id',
            hidden: true,
            name: 'minimumCallSetupId'
        }, {
            fieldLabel: 'UpdateCount',
            hidden: true,
            name: 'updateCount'
        },
        /* end hidden field */
        {
            xtype: 'combo',
            selectOnFocus: true,
            fieldLabel: 'Union Local',
            maxWidth: 300,
            bind: {
                store: '{contractUnionComboListByContractId}'
            },
            valueField: 'contractUnionId',
            displayField: 'unionId',
            queryMode: 'local',
            forceSelection: true,
            name: 'contractUnionId',
            reference: 'contractUnoinLocalCmb',
            listeners: {
                select: 'onContractUnionLocalSelect'
            }
        }, {
            xtype: 'combo',
            selectOnFocus: true,
            fieldLabel: 'Schedule',
            maxWidth: 300,
            bind: {
                store: '{contractUnionScheduleComboListByUnionId}'
            },
            valueField: 'contractUnionScheduleId',
            displayField: 'scheduleCode',
            queryMode: 'local',
            forceSelection: true,
            name: 'contractUnionScheduleId',
            reference: 'contractUnoinScheduleCmb',
            listeners: {
                select: 'onContractUnionLocalScheduleSelect'
            }
        }, {
            xtype: 'combo',
            selectOnFocus: true,
            fieldLabel: 'Occ Code',
            maxWidth: 400,
            bind: {
                store: '{contractUnionScheduleOccupationComboListByScheduleId}'
            },
            valueField: 'contractUnionScheduleOccupationId',
            displayField: 'occupationCode',
            tpl: Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{occupationCode} - {description}', '</div>', '</tpl>'),
            queryMode: 'local',
            // forceSelection : true,
            editable: true,
            reference: 'occupationCodeCmb',
            name: 'contractUnionScheduleOccupationId'
        }, {
            xtype: 'combo',
            selectOnFocus: true,
            fieldLabel: 'Budget',
            valueField: 'lookupId',
            displayField: 'value',
            queryMode: 'local',
            // forceSelection : true,
            reference: 'budgetCmb',
            maxWidth: 300,
            bind: {
                store: '{budgetList}'
            },
            // listConfig : {
            // minWidth : 200
            // },
            name: 'budgetTypeId'
        }, {
            xtype: 'combo',
            selectOnFocus: true,
            fieldLabel: 'Special Rule',
            valueField: 'lookupId',
            displayField: 'value',
            queryMode: 'local',
            // forceSelection : true,
            maxWidth: 400,
            listConfig: {
                minWidth: 250
            },
            bind: {
                store: '{specialRuleList}'
            },
            name: 'projectSpecialRuleId',
            reference: 'projectSpecialRuleCmb'
        }, {
            xtype: 'combo',
            selectOnFocus: true,
            fieldLabel: 'Project Category',
            valueField: 'lookupId',
            displayField: 'value',
            queryMode: 'local',
            // forceSelection : true,
            maxWidth: 400,
            // listConfig : {
            // minWidth : 250
            // },
            bind: {
                store: '{projectCategoryList}'
            },
            name: 'projectCategoryId',
            reference: 'projectCategoryCmb'
        }, {
            xtype: 'combo',
            selectOnFocus: true,
            fieldLabel: 'Work Zone',
            valueField: 'workZone',
            displayField: 'workZone',
            queryMode: 'local',
            // forceSelection : true,
            maxWidth: 400,
            listConfig: {
                minWidth: 300
            },
            bind: {
                store: '{workZoneComboList}'
            },
            reference: 'workZoneCmb',
            name: 'workZone'
        }, {
            xtype: 'combo',
            selectOnFocus: true,
            fieldLabel: 'Prod',
            valueField: 'prodValue',
            displayField: 'prodValue',
            queryMode: 'local',
            maxWidth: 400,
            // listConfig : {
            // minWidth : 200
            // },
            bind: {
                store: '{prodComboList}'
            },
            name: 'prod'
        }, {
            xtype: 'combo',
            selectOnFocus: true,
            fieldLabel: 'Day Type',
            valueField: 'workStatus',
            displayField: 'workStatusDescription',
            queryMode: 'local',
            maxWidth: 300,
            bind: {
                store: '{dayTypeComboList}'
            },
            listConfig: {
                minWidth: 250
            },
            name: 'dayType'
        }, {
            xtype: 'combo',
            selectOnFocus: true,
            fieldLabel: 'Day Number',
            bind: {
                store: '{dayNumberComboList}'
            },
            valueField: 'dayNumber',
            displayField: 'description',
            queryMode: 'local',
            // forceSelection : true,
            maxWidth: 400,
            // listConfig : {
            // minWidth : 300
            // },
            name: 'dayNumber'
        }, {
            xtype: 'combo',
            selectOnFocus: true,
            fieldLabel: 'Day of Week',
            valueField: 'dayOfWeek',
            displayField: 'dayOfWeekDescription',
            queryMode: 'local',
            // forceSelection : true,
            maxWidth: 400,
            // listConfig : {
            // minWidth : 200
            // },
            bind: {
                store: '{dayOfWeekList}'
            },
            name: 'dayOfWeek'
        }, {
            xtype: 'numberfield',
            fieldLabel: 'Number Of Days Worked',
            allowDecimals: false,
            maxWidth: 200,
            maxLength: 1,
            maxValue: 7,
            minValue: 0,
            /* allowBlank : false, */
            hideTrigger: true,
            keyNavEnabled: false,
            mouseWheelEnabled: false,
            name: 'numberOfDaysWorked'
        }, {
            xtype: 'container',
            layout: 'hbox',
            defaults: {
                xtype: 'customnumberfield',
                decimalPrecision: 2,
                minValue: 0,
                maxValue: 99
            },
            items: [
                {
                    fieldLabel: 'Min Call Hours',
                    reference: 'minimumCallHours',
                    name: 'minimumCallHours',
                    maxWidth: 300,
                    maxLength: 5,
                    allowBlank: false,
                    value: 0.00
                },
                {
                    fieldLabel: '# Work Hours more than',
                    reference: 'workHoursMoreThan',
                    name: 'workHoursMoreThan',
                    value: 0.00,
                    width: 270,
                    maxLength: 5,
                    labelWidth: 150,
                    allowBlank: true,
                    margin: '0 0 5 20'
                },
                {
                    fieldLabel: 'Min Call',
                    reference: 'minCall',
                    name: 'minCall',
                    value: 0.00,
                    width: 190,
                    maxLength: 5,
                    labelWidth: 70,
                    allowBlank: true,
                    margin: '0 20 5 20'
                }
            ]
        }, {
            xtype: 'container',
            layout: 'hbox',
            defaults: {
                labelWidth: 150,
                width: '50%'
            },
            items: [{
                xtype: 'customnumberfield',
                fieldLabel: 'RPV Min Call Hours',
                maxWidth: 300,
                maxLength: 6,
                maxValue: 99,
                minValue: 0,
                decimalPrecision: 2,
                /* allowBlank : false, */
                name: 'rpvMinimumCallHours'
            }, {
                xtype: 'customnumberfield',
                fieldLabel: 'RPV Min Call Mult(100 = 1x)',
                decimalPrecision: 0,
                margin: '0 0 0 20',
                labelWidth: 180,
                maxWidth: 300,
                maxLength: 4,
                minValue: 0,
                hideTrigger: true,
                keyNavEnabled: false,
                mouseWheelEnabled: false,
                /* allowBlank : false, */
                name: 'rpvMinimumCallMult'
            }]
        }, {
            xtype: 'container',
            layout: 'hbox',
            padding: '5 5 0 0',
            items: [{
                xtype: 'displayfield',
                fieldLabel: 'Last updated By'
            }, {
                xtype: 'displayfield',
                name: 'userId'
            }, {
                xtype: 'displayfield',
                labelSeparator: '',
                margin: '0 0 0 10',
                labelWidth: 15,
                fieldLabel: ' @ '
            }, {
                xtype: 'displayfield',
                margin: '0 0 0 10',
                name: 'updateDatetime'
            }]
        }

    ]
});