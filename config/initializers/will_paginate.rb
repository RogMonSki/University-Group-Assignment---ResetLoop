# frozen_string_literal: true

# Bootstrap-styled pagination renderer for will_paginate.
class BootstrapPaginationRenderer < WillPaginate::ActionView::LinkRenderer
  def container_attributes
    { class: 'pagination justify-content-center' }
  end

  def page_number(page)
    if page == current_page
      tag(:li, tag(:span, page, class: 'page-link'), class: 'page-item active')
    else
      tag(:li, link(page, page, class: 'page-link', rel: rel_value(page)), class: 'page-item')
    end
  end

  def gap
    tag(:li, tag(:span, '…', class: 'page-link'), class: 'page-item disabled')
  end

  def previous_page
    num = @collection.current_page > 1 ? @collection.current_page - 1 : nil
    previous_or_next_page(num, '«', 'page-item')
  end

  def next_page
    num = @collection.current_page < total_pages ? @collection.current_page + 1 : nil
    previous_or_next_page(num, '»', 'page-item')
  end

  def previous_or_next_page(page, text, _classname)
    if page
      tag(:li, link(text, page, class: 'page-link'), class: 'page-item')
    else
      tag(:li, tag(:span, text, class: 'page-link'), class: 'page-item disabled')
    end
  end
end
