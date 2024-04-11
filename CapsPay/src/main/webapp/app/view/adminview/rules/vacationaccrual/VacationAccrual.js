

Ext.define('CapsPay.view.adminview.rules.vacationaccrual.VacationAccrual', {
    extend : 'CapsPay.view.common.CustomForm',
    xtype : 'rules-vacationaccrual',
    title : 'Vacation Accrual',
    requires : ['CapsPay.view.common.CustomForm','CapsPay.view.adminview.rules.vacationaccrual.VacationAccrualController', 'CapsPay.view.adminview.rules.vacationaccrual.VacationAccuralModel'],
    controller : 'rules-vacationaccrual-viewctrl',
    viewModel : {
        type : 'rules-vacationaccrual-viewmodel'
    },
    bodyPadding : '15 0 5 10',
    reference : 'vacationAccrual',
    isDeleteBtn : true,
    autoScroll : true,
    layout : {
        type : 'anchor',

    },
    fieldDefaults : {
        labelSeparator : '',
        fieldSeparator : ''
    },
    items : [{
        columnWidth : 1.76,
        xtype : 'container',
        margin : '0 0 0 50',
        maxWidth : 530,
        layout : {
            type : 'vbox',
            align : 'stretch',
            pack : 'start'
        },
        items : [{
            xtype : 'fieldcontainer',
            layout : {
                type : 'column',
                pack : 'start'
            },
            items : [{
                xtype : 'numberfield',
                name : 'waitPeriod',
                hideTrigger : true,
                margin : '0 0 0 10',
                width : 127,
                labelWidth : 70,
                fieldLabel : 'Wait Period',
                reference : 'waitPeriod',
                flex : 1
            },{
                xtype : 'numberfield',
                hideTrigger : true,
                margin : '0 0 0 10',
                width : 190,
                labelWidth : 120,
                fieldLabel : 'Base Hour Per Year',
                flex : 1,
                defaultValue : 2080,
                disabled : true,
                name: 'baseHourPerYear',
                reference: 'baseHourPerYear'
            },{
                xtype : 'checkbox',
                labelWidth : 60,
                maxWidth : 110,
                width : '15%',
                margin : '0 0 0 0',
                labelAlign : 'right',
                fieldLabel : 'Active',
                checked : true,
                name : 'isActive',
                inputValue : 1,
                uncheckedValue : 0,
                reference : 'isActive'
            }]
        }]
    },
       {
        xtype : 'form',
        border : false,
        style : 'padding-top : 30px;',
        layout : {
            type : 'vbox',
            align : 'stretch'
        },
        items : [{
            xtype : 'form',
            border : false,
            width : 700,
            layout : 'hbox',
            margin : '0 0 0 50',
            reference : 'vacationAccuralForm',
            defaults : {
                labelSeparator : ''
            },
            layout : {
                type : 'column',
                pack : 'start'
            },
            items : [{
                margin : '0 0 0 136',
                width : 75,
                labelWidth : 100,
                xtype : 'label',
                html : 'Duration in days',
                flex : 1
            }, {
                margin : '0 0 0 10',
                width : 75,
                labelWidth: 100,
                xtype : 'label',
                html : 'Accrual Hours',
                flex : 1
            }, {
                margin : '0 0 0 10',
                width : 75,
                labelWidth: 100,
                xtype : 'label',
                html : 'Max Accural Hours',
                flex : 1
            },
                {
                    margin : '0 0 0 10',
                    width : 75,
                    labelWidth: 100,
                    xtype : 'label',
                    html : 'Accrual Rate',
                    flex : 1
                }]
        },
            {
                xtype : 'form',
                border : false,
                layout : 'hbox',
                margin: '0 0 0 50',
                reference : 'Band1Form',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'displayfield',
                    fieldLabel : 'Band 1 (91-365)',
                    labelWidth : 100,
                    margin: '0 0 0 10'
                }, {
                    xtype : 'customnumberfield',
                    hidden : true,
                    name : 'vacationAccrualId'
                },{
                    width : 76,
                    xtype : 'numberfield',
                    hideTrigger : true,
                    name : 'band1Duration',
                    margin : '0 0 0 19',
                },  {
                    margin : '0 0 0 10',
                    width : 75,
                    xtype : 'numberfield',
                    hideTrigger : true,
                    name : 'band1AccrualHours',
                    listeners : {
                        change : 'onBand1AccrualHoursChange'
                    }
                }, {
                    margin : '0 0 0 10',
                    width : 75,
                    xtype : 'numberfield',
                    name : 'band1MaxAccrualHours',
                    hideTrigger : true,
                    referene : 'band1MaxAccrualHours',
                    listeners : {
                        change : 'onBand1MaxAccrualHoursChange'
                    }
                },{
                    margin : '0 0 0 10',
                    width : 75,
                    xtype : 'numberfield',
                    name : 'band1AccrualRate',
                    hideTrigger : true,
                    referene : 'band1AccrualRate',
                   readOnly : true
                } ]
            },
            {
                xtype : 'form',
                border : false,
                layout : 'hbox',
                margin: '0 0 0 50',
                reference : 'Band2Form',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'displayfield',
                    fieldLabel : 'Band 2 (366-1825)',
                    labelWidth : 120,
                    margin: '0 0 0 10'
                },  {
                    xtype : 'customnumberfield',
                    hidden : true,
                    name : 'vacationAccrualId'
                },{
                    width : 75,
                    xtype : 'numberfield',
                    name : 'band2Duration',
                    hideTrigger : true
                },  {
                    margin : '0 0 0 10',
                    width : 76,
                    xtype : 'numberfield',
                    name : 'band2AccrualHours',
                    hideTrigger : true,
                    listeners: {
                        change: 'onBand2AccrualHoursChange'
                    }
                }, {
                    margin : '0 0 0 9',
                    width : 75,
                    xtype : 'numberfield',
                    name : 'band2MaxAccrualHours',
                    referene : 'band2MaxAccrualHours',
                    hideTrigger : true,
                    listeners : {
                        change : 'onBand2MaxAccrualHoursChange'
                    }
                },
                    {
                        margin : '0 0 0 10',
                        width : 75,
                        xtype : 'numberfield',
                        name : 'band2AccrualRate',
                        hideTrigger : true,
                        referene : 'band2AccrualRate',
                        readOnly : true
                    } ]
            },
            {
                xtype : 'form',
                border : false,
                layout : 'hbox',
                margin: '0 0 0 50',
                reference : 'Band3Form',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'displayfield',
                    fieldLabel : 'Band 3 (1826-3650)',
                    labelWidth : 120,
                    margin : '0 0 0 10'
                }, {
                    xtype : 'customnumberfield',
                    hidden : true,
                    name : 'vacationAccrualId'
                }, {
                    width : 75,
                    xtype : 'numberfield',
                    name : 'band3Duration',
                    hideTrigger : true
                },  {
                    margin : '0 0 0 10',
                    width : 76,
                    xtype : 'numberfield',
                    name : 'band3AccrualHours',
                    hideTrigger : true,
                    listeners: {
                        change: 'onBand3AccrualHoursChange'
                    }
                }, {
                    margin : '0 0 0 10',
                    width : 75,
                    xtype : 'numberfield',
                    name : 'band3MaxAccrualHours',
                    referene : 'band3MaxAccrualHours',
                    hideTrigger : true,
                    listeners: {
                        change: 'onBand3MaxAccrualHoursChange'
                    }
                },
                    {
                        margin : '0 0 0 10',
                        width : 75,
                        xtype : 'numberfield',
                        name : 'band3AccrualRate',
                        hideTrigger : true,
                        referene : 'band3AccrualRate',
                        readOnly : true
                    } ]
            },{
                xtype : 'form',
                border : false,
                layout : 'hbox',
                margin: '0 0 0 50',
                reference : 'Band4Form',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'displayfield',
                    fieldLabel : 'Band 4 (3650-0)',
                    labelWidth : 120,
                    margin : '0 0 0 10'
                }, {
                    xtype : 'customnumberfield',
                    hidden : true,
                    name : 'vacationAccrualId'
                }, {
                    width : 75,
                    xtype : 'numberfield',
                    name : 'band4Duration',
                    hideTrigger : true
                },  {
                    margin : '0 0 0 10',
                    width : 76,
                    xtype : 'numberfield',
                    name : 'band4AccrualHours',
                    hideTrigger : true,
                    listeners: {
                        change: 'onBand4AccrualHoursChange'
                    }
                }, {
                    margin : '0 0 0 10',
                    width : 75,
                    xtype : 'numberfield',
                    name : 'band4MaxAccrualHours',
                    referene : 'band4MaxAccrualHours',
                    hideTrigger : true,
                    listeners: {
                        change: 'onBand4MaxAccrualHoursChange'
                    }
                },
                    {
                        margin : '0 0 0 10',
                        width : 75,
                        xtype : 'numberfield',
                        name : 'band4AccrualRate',
                        hideTrigger : true,
                        referene : 'band4AccrualRate',
                        readOnly : true
                    } ]
            }
        ]
    },
        {
            columnWidth : 1.76,
            xtype : 'container',
            margin : '5 0 0 10',
            maxWidth : 530,
            layout : {
                type : 'vbox',
                align : 'stretch',
                pack : 'start'
            },
            items : [{
                xtype : 'fieldcontainer',
                layout : {
                    type : 'column',
                    pack : 'start'
                },
                items : [{
                    xtype : 'displayfield',
                    fieldLabel : 'Last updated By',
                    labelWidth : 140,
                    name : 'updateUser',
                    margin : '0 0 0 47',
                    flex : 1,
                    reference : 'updateUser'
                }, {
                    xtype : 'displayfield',
                    fieldLabel : '@',
                    labelWidth : 20,
                    name : 'updateDatetime',
                    margin : '0 0 0 20',
                    flex : 1,
                    reference : 'updateDatetime'
                }]
            }]
        }]
});