# Ticket stubs: the ratings a user marked "seen at the cinema", shown as
# cinema tickets. The stub details (date, cinema, screen, showtime) live on
# the rating and are all optional.
class TicketStubsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_stub, only: [:edit, :update]

  def index
    @user = User.find(params[:user_id])
    all = @user.ratings.at_cinema.to_a
    # Numbered in the order they were seen, oldest = No. 1
    @numbers = all.sort_by(&:stub_sort_key).each_with_index.to_h { |r, i| [r.id, i + 1] }
    @years = all.map { |r| r.stub_date.year }.uniq.sort.reverse
    @year = params[:year].to_i if @years.include?(params[:year].to_i)
    @stubs = all.sort_by(&:stub_sort_key).reverse
    @stubs = @stubs.select { |r| r.stub_date.year == @year } if @year
    @total = all.size
    @films = FilmDetail.for(@stubs.map(&:api_id))
  end

  def edit
    @film = FilmDetail.for([@stub.api_id])[@stub.api_id]
    @fresh = params[:new].present?
  end

  helper_method :stub_number

  def update
    if @stub.update(stub_params)
      redirect_to user_ticket_stubs_path(current_user)
    else
      @film = FilmDetail.for([@stub.api_id])[@stub.api_id]
      @fresh = params[:new].present?
      render :edit, status: :unprocessable_entity
    end
  end

  private

  # The stub's position among the user's cinema trips, oldest = No. 1
  def stub_number(stub)
    current_user.ratings.at_cinema.to_a.sort_by(&:stub_sort_key).index { |r| r.id == stub.id }.to_i + 1
  end

  def set_stub
    @stub = current_user.ratings.at_cinema.find(params[:id])
  end

  def stub_params
    params.require(:rating).permit(:seen_on, :cinema, :screen, :showtime)
  end
end
