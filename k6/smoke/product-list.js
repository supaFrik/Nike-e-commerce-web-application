import http from 'k6/http';
import {check} from 'k6';
import {Trend} from "k6/metrics";

const productListTrend = new Trend("product_list_duration");

export const options = {
    tags: {
        test_type: 'smoke',
    },
    vus: 1,
    duration: '30s',
    thresholds: {
        http_req_failed: ['rate<0.01'],
        http_req_duration: ['p(95)<500'],
    },
};

export default function (){
    // Send GET request to API (docker environment)
    const response = http.get(
        'http://app:8080/products/list/data?categoryId=3&sort=newest'
    );

    productListTrend.add(response.timings.duration);

    check(response,{
        'status is 200': (r) => r.status === 200,
        'Body has content': (r) => {
            const body = JSON.parse(r.body);
            return body.content !== undefined && body.content.length > 0;
        },
        'Total elements > 0': (r) => {
            const totalElements = JSON.parse(r.body).totalElements;
            return totalElements > 0;
        },
    });
}