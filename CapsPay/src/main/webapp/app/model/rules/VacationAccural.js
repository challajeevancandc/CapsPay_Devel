Ext.define('CapsPay.model.rules.VacationAccrual', {
    extend: 'Ext.data.Model',
    // idProperty: 'waitPeriod',
    fields: [{
        name: 'vacationAccuralId',
        type: 'int'
    }, {
        name: 'band',
        type: 'int'
    }, {
        name: 'clientId',
        type: 'int'
    }, {
        name: 'waitPeriod',
        type: 'int'
    }, {
        name: 'accuralHours',
        type: 'int'
    }, {
        name: 'duration',
        type: 'int'
    }, {
        name: 'maxAccuralHours',
        type: 'int'
    }, {
        name: 'deleted',
        type: 'int'
    },
        {
            name: 'updatedOn',
            type: 'date',
            convert: function (v, record) {
                return Ext.util.Format.date(new Date(record.data.updatedOn), Helper.getDefaultDateTimeFormat());
            }
        }, {
            name: 'updateCount',
            type: 'int'
        }, {
            name: 'updatedBy',
            type: 'int'
        }
        , {
            name: 'userId',
            type: 'string'
        }
        ]
});