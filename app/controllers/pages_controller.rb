class PagesController < ApplicationController
  def show
    @page = PageContent.published.find_by!(key: params[:id])
  end
end
