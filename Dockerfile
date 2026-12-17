# nginx с модулем ngx_http_subs_filter_module (нужен для sub_filter по любым типам ответа)
FROM banian/nginx-extras

ADD default.conf /etc/nginx/conf.d/default.conf
