/**
 * This class is the view model for the holiday date detail view of the application.
 *
 * @author kshahu
 *
 */
Ext.define('CapsPay.view.adminview.setup.holidaydates.HolidayDateModel', {
    extend: 'Ext.app.ViewModel',
    requires: ['CapsPay.model.setup.HolidayDate'],
    alias: 'viewmodel.setup-holidaydate-viewmodel',
    stores: {
        /* holiday date store declaration */
        setupHolidayDatesList: {
            model: 'CapsPay.model.setup.HolidayDate',
            autoLoad: false,
            autoDestroy: true,
            proxy: {
                type: 'ajax',
                url: 'holidayDateController/getHolidayDateList',
                reader: {
                    type: 'json',
                    rootProperty: ''
                }
            }
        },
        // for Holiday combo
        holidayComboList: {
            model: 'CapsPay.model.system.HolidayDefinition',
            autoLoad: true,
            autoDestroy: true,
            proxy: {
                type: 'ajax',
                url: 'holidayDefinitionController/getHolidayDefinitionComboList',
                reader: {
                    type: 'json',
                    rootProperty: ''
                }
            }
        },
        // for Year Combo list
        holidayYearsList: {
            fields: ['year', 'description'],
            data: [{
                "year": "2013",
                "description": ""
            }, {
                "year": "2014",
                "description": ""
            }, {
                "year": "2015",
                "description": ""
            }, {
                "year": "2016",
                "description": ""
            }, {
                "year": "2017",
                "description": ""
            }, {
                "year": "2018",
                "description": ""
            }, {
                "year": "2019",
                "description": ""
            }, {
                "year": "2020",
                "description": ""
            }, {
                "year": "2021",
                "description": ""
            }, {
                "year": "2022",
                "description": ""
            }, {
                "year": "2023",
                "description": ""
            }, {
                "year": "2024",
                "description": ""
            }, {
                "year": "2025",
                "description": ""
            }, {
                "year": "2026",
                "description": ""
            }
            ]
        }
        /* declaration end */
    }
});