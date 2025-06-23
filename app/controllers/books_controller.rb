class BooksController < ApplicationController
  before_action :set_book, only: %i[ edit update destroy ]

  # GET /books or /books.json
  def index
    page = params[:page]&.to_i || 1
    per_page = params[:per_page]&.to_i || 10
    cache_key = [ :books, page, per_page ]

    # NOTE: the array os keys will be evaluated with .joins('/'). e.g. [:books, 1, 10] will be evaluated as "books/1/10"
    @books = Rails.cache.fetch(cache_key, expires_in: 2.minutes) do
      Rails.logger.info "► #{cache_key} → Carregando do banco de dados e salvando no cache!"
      Book.includes(:author).limit(per_page).offset((page.to_i - 1) * per_page.to_i)
    end

    # The line below will not cache the result. Used to test the view cache - see app/views/books/index.html.erb:19
    # @books = Book.includes(:author).order(updated_at: :desc).limit(per_page).offset((page.to_i - 1) * per_page.to_i)

    # This cache will work only if the cache is enabled in the development environment.
    # You can enable it by running `rails dev:cache` in the terminal.
    # If the cache is not enabled, this line will return nil.
    # Rails.logger.info "#{cache_key} → #{Rails.cache.read(cache_key)}"
    # NOTE: if you try to acess this cache value in the Rails console, it will return nil due the MemoryStore that don't shared cache between processes.
    # If you want to acess the cache in multiple processes (e.g. Rails console, multiple dynos, etc.) consider using a different cache store like Redis.
  end

  # GET /books/1 or /books/1.json
  def show
    cache_key = [ :books, params[:id] ]
    # cache_key_with_version will build a cache key that includes the book's id and updated_at timestamp.
    @book = Rails.cache.fetch(cache_key, expires_in: 10.seconds) do
      Rails.logger.info "► #{cache_key} → Carregando do banco de dados e salvando no cache!"
      Book.includes(:author).find(params[:id])
    end
  end

  # GET /books/new
  def new
    @book = Book.new
  end

  # GET /books/1/edit
  def edit
  end

  # POST /books or /books.json
  def create
    @book = Book.new(book_params)

    respond_to do |format|
      if @book.save
        format.html { redirect_to @book, notice: "Book was successfully created." }
        format.json { render :show, status: :created, location: @book }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @book.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /books/1 or /books/1.json
  def update
    respond_to do |format|
      if @book.update(book_params)
        format.html { redirect_to @book, notice: "Book was successfully updated." }
        format.json { render :show, status: :ok, location: @book }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @book.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /books/1 or /books/1.json
  def destroy
    @book.destroy!

    respond_to do |format|
      format.html { redirect_to books_path, status: :see_other, notice: "Book was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_book
      @book = Book.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def book_params
      params.expect(book: [ :author_id, :title ])
    end
end
